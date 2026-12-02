-- Sprint 3: guard logs a walk-in visitor, the resident approves in real time,
-- push notifications with SMS fallback, visitor photos.
-- FR-GATE-02, FR-PLAT-05, NFR-01, NFR-06.

-- ---------------------------------------------------------------------------
-- A visit's gate must belong to the visit's society (as with flats).
-- ---------------------------------------------------------------------------
alter table gates add constraint gates_id_society_key unique (id, society_id);
alter table visits add constraint visits_gate_society_fk
  foreign key (gate_id, society_id) references gates (id, society_id) on delete set null (gate_id);

alter table visits
  add column purpose text,
  -- How the decision was made: in the app, by the guard after a phone call,
  -- or by a pre-approval code (sprint 4).
  add column decision_channel text check (decision_channel in ('app', 'guard_call', 'pre_approved'));

-- ---------------------------------------------------------------------------
-- Guards may log visits and read them, but not edit them freely: every
-- status change goes through guard_visit_action, which only allows real
-- transitions and records who made them. Before this, the guard policy
-- allowed any UPDATE, so a guard could mark a visit "approved" on a
-- resident's behalf without a trace.
-- ---------------------------------------------------------------------------
drop policy guard_visits on visits;
create policy guard_reads_visits on visits for select using (is_guard(society_id));
create policy guard_logs_visits on visits for insert with check (
  is_guard(society_id) and status = 'pending' and logged_by = auth.uid()
  and decided_by is null and entered_at is null and exited_at is null
);

-- Residents decide in the app. (Replaces the sprint-0 version to record the channel.)
create or replace function decide_visit(p_visit uuid, p_decision visit_status)
returns visits language plpgsql security definer set search_path = public as $$
declare
  v visits;
begin
  if p_decision not in ('approved', 'denied', 'left_at_gate') then
    raise exception 'invalid decision %', p_decision;
  end if;
  update visits
     set status = p_decision, decided_by = auth.uid(), decided_at = now(), decision_channel = 'app'
   where id = p_visit and status = 'pending' and is_resident_of(unit_id)
  returning * into v;
  if not found then
    raise exception 'visit not found, already decided, or not for your unit';
  end if;
  return v;
end $$;

-- What a guard can do to a visit:
--   approved_by_call / denied_by_call  pending  -> approved / denied  (resident answered the phone)
--   cancel                             pending  -> expired            (visitor left before an answer)
--   let_in                             approved -> inside
--   exit                               inside   -> exited
create function guard_visit_action(p_visit uuid, p_action text)
returns visits language plpgsql security definer set search_path = public as $$
declare
  v visits;
  v_from visit_status;
  v_to visit_status;
begin
  select * into v from visits where id = p_visit;
  if not found or not is_guard(v.society_id) then
    raise exception 'visit not found at your gate';
  end if;

  select f, t into v_from, v_to from (values
    ('approved_by_call', 'pending'::visit_status, 'approved'::visit_status),
    ('denied_by_call', 'pending', 'denied'),
    ('cancel', 'pending', 'expired'),
    ('let_in', 'approved', 'inside'),
    ('exit', 'inside', 'exited')
  ) as rules (a, f, t) where a = p_action;
  if v_to is null then
    raise exception 'unknown action %', p_action;
  end if;
  if v.status <> v_from then
    raise exception 'cannot % a visit that is %', replace(p_action, '_', ' '), v.status;
  end if;

  update visits set
    status = v_to,
    decided_by = case when p_action in ('approved_by_call', 'denied_by_call') then auth.uid() else decided_by end,
    decided_at = case when p_action in ('approved_by_call', 'denied_by_call') then now() else decided_at end,
    decision_channel = case when p_action in ('approved_by_call', 'denied_by_call') then 'guard_call' else decision_channel end,
    entered_at = case when p_action = 'let_in' then now() else entered_at end,
    exited_at = case when p_action = 'exit' then now() else exited_at end
  where id = p_visit
  returning * into v;
  return v;
end $$;

-- ---------------------------------------------------------------------------
-- Push tokens (FR-PLAT-05). One row per device; a device that changes hands
-- moves to whoever registered it last.
-- ---------------------------------------------------------------------------
create table push_tokens (
  token text primary key,
  user_id uuid not null references auth.users on delete cascade,
  platform text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);
create index on push_tokens (user_id);
alter table push_tokens enable row level security;
create policy own_tokens on push_tokens for select using (user_id = auth.uid());

create function register_push_token(p_token text, p_platform text) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'log in first';
  end if;
  insert into push_tokens (token, user_id, platform) values (p_token, auth.uid(), p_platform)
  on conflict (token) do update set user_id = auth.uid(), platform = excluded.platform, updated_at = now();
end $$;

create function unregister_push_token(p_token text) returns void
language sql security definer set search_path = public as $$
  delete from push_tokens where token = p_token and user_id = auth.uid();
$$;

-- Who to notify about a visit: everyone living in the flat, with their
-- devices and phone (for the SMS fallback). Used by the notify-visit Edge
-- Function with the service role only.
create function visit_notification_targets(p_visit uuid)
returns table (user_id uuid, phone text, tokens text[])
language sql stable security definer set search_path = public as $$
  select m.user_id,
         coalesce(p.phone, '+' || ltrim(au.phone, '+')),
         coalesce(array_agg(t.token) filter (where t.token is not null), '{}')
  from visits v
  join memberships m on m.unit_id = v.unit_id and m.status = 'active' and m.role in ('owner', 'tenant', 'family')
  join auth.users au on au.id = m.user_id
  left join profiles p on p.id = m.user_id
  left join push_tokens t on t.user_id = m.user_id
  where v.id = p_visit
  group by m.user_id, p.phone, au.phone;
$$;

-- ---------------------------------------------------------------------------
-- Visitor photos: private bucket, one folder per society:
--   visitor-photos/<society_id>/<visit_id>.jpg
-- Guards upload to their own society's folder; guards, the committee and
-- the visited flat can view. Kept 90 days (NFR-15); deleting the files is
-- part of the sprint-5 retention job.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('visitor-photos', 'visitor-photos', false, 524288, array['image/jpeg'])
on conflict (id) do nothing;

create function photo_society(p_name text) returns uuid
language plpgsql immutable as $$
begin
  return (storage.foldername(p_name))[1]::uuid;
exception when invalid_text_representation then
  return null;
end $$;

create policy guards_upload_visitor_photos on storage.objects for insert to authenticated
  with check (bucket_id = 'visitor-photos' and is_guard(photo_society(name)));
create policy view_visitor_photos on storage.objects for select to authenticated using (
  bucket_id = 'visitor-photos' and (
    is_guard(photo_society(name)) or is_manager(photo_society(name))
    or exists (select 1 from visits v where v.photo_path = name and is_resident_of(v.unit_id))
  )
);

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function guard_visit_action(uuid, text) from public, anon, authenticated;
revoke execute on function register_push_token(text, text) from public, anon, authenticated;
revoke execute on function unregister_push_token(text) from public, anon, authenticated;
revoke execute on function visit_notification_targets(uuid) from public, anon, authenticated;
revoke execute on function decide_visit(uuid, visit_status) from public, anon, authenticated;

grant execute on function guard_visit_action(uuid, text) to authenticated;
grant execute on function register_push_token(text, text) to authenticated;
grant execute on function unregister_push_token(text) to authenticated;
grant execute on function decide_visit(uuid, visit_status) to authenticated;
grant execute on function visit_notification_targets(uuid) to service_role;
