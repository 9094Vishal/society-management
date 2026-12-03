-- Sprint 9: notices, emergency broadcast, helpdesk.
-- FR-COM-01, FR-COM-04, FR-HELP-01, FR-HELP-02 (pilot: manual assignment,
-- automatic SLA escalation), FR-HELP-03.

-- ---------------------------------------------------------------------------
-- Notices: targeted, read receipts, pinning (FR-COM-01)
-- ---------------------------------------------------------------------------
alter table notices
  add column audience_blocks uuid[],         -- null: every block
  add column audience_roles member_role[],   -- null: every role
  add column expires_at timestamptz;

-- Whether the caller is in a notice's audience. The committee sees every notice.
create function notice_visible(p_society uuid, p_blocks uuid[], p_roles member_role[]) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(is_manager(p_society), false) or exists (
    select 1 from memberships m left join units u on u.id = m.unit_id
    where m.society_id = p_society and m.user_id = auth.uid() and m.status = 'active'
      and (p_roles is null or m.role = any (p_roles))
      and (p_blocks is null or u.block_id = any (p_blocks))
  );
$$;
revoke execute on function notice_visible(uuid, uuid[], member_role[]) from public, anon;
grant execute on function notice_visible(uuid, uuid[], member_role[]) to authenticated;

drop policy read_notices on notices;
create policy read_notices on notices for select using (notice_visible(society_id, audience_blocks, audience_roles));
-- Read receipts only for notices one can see.
drop policy own_reads on notice_reads;
create policy own_reads on notice_reads for select using (user_id = auth.uid());
create policy mark_read on notice_reads for insert with check (
  user_id = auth.uid() and exists (select 1 from notices n where n.id = notice_id)
);
alter publication supabase_realtime add table notices;

-- Who a notice reaches, with read counts, for the committee.
create function notice_stats(p_society uuid)
returns table (notice_id uuid, audience_count int, read_count int)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can see read receipts';
  end if;
  return query
    select n.id,
           (select count(distinct m.user_id)::int from memberships m left join units u on u.id = m.unit_id
             where m.society_id = n.society_id and m.status = 'active'
               and (n.audience_roles is null or m.role = any (n.audience_roles))
               and (n.audience_blocks is null or u.block_id = any (n.audience_blocks))),
           (select count(*)::int from notice_reads r where r.notice_id = n.id)
    from notices n where n.society_id = p_society;
end $$;

-- Who to notify about a notice (broadcast-notice Edge Function, service role).
create function notice_targets(p_notice uuid)
returns table (phone text, tokens text[])
language sql stable security definer set search_path = public as $$
  select coalesce(pr.phone, '+' || ltrim(au.phone, '+')),
         coalesce(array_agg(distinct t.token) filter (where t.token is not null), '{}')
  from notices n
  join memberships m on m.society_id = n.society_id and m.status = 'active'
  left join units u on u.id = m.unit_id
  join auth.users au on au.id = m.user_id
  left join profiles pr on pr.id = m.user_id
  left join push_tokens t on t.user_id = m.user_id
  where n.id = p_notice
    and (n.audience_roles is null or m.role = any (n.audience_roles))
    and (n.audience_blocks is null or u.block_id = any (n.audience_blocks))
  group by m.user_id, pr.phone, au.phone;
$$;

-- ---------------------------------------------------------------------------
-- Helpdesk categories with SLAs (FR-HELP-02)
-- ---------------------------------------------------------------------------
create table ticket_categories (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  name text not null,
  sla_hours int not null default 48 check (sla_hours between 1 and 720),
  active boolean not null default true,
  unique (society_id, name),
  unique (id, society_id)
);
alter table ticket_categories enable row level security;
create policy read_categories on ticket_categories for select using (is_member(society_id));
create policy manage_categories on ticket_categories for all using (is_manager(society_id)) with check (is_manager(society_id));

create function seed_ticket_categories(p_society uuid) returns void
language sql security definer set search_path = public as $$
  insert into ticket_categories (society_id, name, sla_hours) values
    (p_society, 'Lift', 4), (p_society, 'Security', 2), (p_society, 'Water supply', 6),
    (p_society, 'Plumbing', 24), (p_society, 'Electrical', 24), (p_society, 'Housekeeping', 24),
    (p_society, 'Parking', 48), (p_society, 'Other', 72)
  on conflict (society_id, name) do nothing;
$$;
revoke execute on function seed_ticket_categories(uuid) from public, anon, authenticated;
select seed_ticket_categories(id) from societies;

-- New societies get the categories too.
create function societies_seed_categories() returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform seed_ticket_categories(new.id);
  return new;
end $$;
revoke execute on function societies_seed_categories() from public, anon, authenticated;
create trigger societies_seed_categories after insert on societies
  for each row execute function societies_seed_categories();

-- ---------------------------------------------------------------------------
-- Tickets (FR-HELP-01/03)
-- ---------------------------------------------------------------------------
alter table tickets
  add column ticket_no int,
  add column category_id uuid,
  add column photo_paths text[] not null default '{}' check (cardinality(photo_paths) <= 3),
  add column resolved_at timestamptz,
  add column closed_at timestamptz,
  add column escalation_level int not null default 0 check (escalation_level between 0 and 2),
  add constraint tickets_category_society_fk foreign key (category_id, society_id)
    references ticket_categories (id, society_id);
create unique index tickets_no_per_society on tickets (society_id, ticket_no);

alter table ticket_comments add column kind text not null default 'comment' check (kind in ('comment', 'event'));

-- Every new ticket starts open, numbered, with its category's deadline;
-- whatever the caller sent for these is ignored.
create function tickets_prepare() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_hours int;
begin
  insert into invoice_counters (society_id, fy, last_number) values (new.society_id, 'TICKET', 1)
  on conflict (society_id, fy) do update set last_number = invoice_counters.last_number + 1
  returning last_number into new.ticket_no;
  if new.category_id is null then
    select id into new.category_id from ticket_categories where society_id = new.society_id and name = new.category;
  end if;
  if new.category_id is not null then
    select sla_hours, name into v_hours, new.category from ticket_categories where id = new.category_id;
  end if;
  new.status := 'open';
  new.assigned_to := null;
  new.rating := null;
  new.resolved_at := null;
  new.closed_at := null;
  new.escalation_level := 0;
  new.sla_due_at := now() + make_interval(hours => coalesce(v_hours, 72));
  new.created_at := now();
  new.updated_at := now();
  return new;
end $$;
revoke execute on function tickets_prepare() from public, anon, authenticated;
create trigger tickets_prepare before insert on tickets for each row execute function tickets_prepare();

-- Residents cannot edit tickets directly; changes go through ticket_action.
-- (The sprint-0 "manage_tickets" policy lets the committee edit; residents only insert and read.)

create function ticket_event(p_ticket uuid, p_text text) returns void
language sql security definer set search_path = public as $$
  insert into ticket_comments (ticket_id, author_id, body, kind) values (p_ticket, auth.uid(), p_text, 'event');
$$;
revoke execute on function ticket_event(uuid, text) from public, anon, authenticated;

-- The helpdesk's steps. Who may do what:
--   assign   committee/manager; to a committee member or manager of the society
--   start    the assignee or the committee
--   resolve  the assignee or the committee
--   close    whoever raised it, or someone living in the flat; with a 1-5 rating
--   reopen   the same people; the deadline starts again
create function ticket_action(p_ticket uuid, p_action text, p_note text default null,
                              p_assignee uuid default null, p_rating int default null) returns tickets
language plpgsql security definer set search_path = public as $$
declare
  t tickets;
  v_manager boolean;
  v_owner boolean;
  v_assignee boolean;
  v_hours int;
begin
  select * into t from tickets where id = p_ticket for update;
  if not found then
    raise exception 'complaint not found';
  end if;
  -- Each worked out to true/false first: assigned_to is often null, and a null
  -- inside "not (a or b)" would let anyone through (see docs/architecture.md).
  -- (Row-level security policies are safe: there a null counts as false.)
  v_manager := coalesce(is_manager(t.society_id), false);
  v_owner := coalesce(t.raised_by = auth.uid(), false) or coalesce(is_resident_of(t.unit_id), false);
  v_assignee := coalesce(t.assigned_to = auth.uid(), false);
  if not (v_manager or v_owner or v_assignee) then
    raise exception 'complaint not found';
  end if;

  case p_action
    when 'assign' then
      if not v_manager then raise exception 'only the committee or manager can assign'; end if;
      if t.status not in ('open', 'assigned', 'reopened', 'in_progress') then
        raise exception 'cannot assign a complaint that is %', t.status;
      end if;
      if not exists (select 1 from memberships where user_id = p_assignee and society_id = t.society_id
                     and status = 'active' and role in ('manager', 'committee', 'admin')) then
        raise exception 'assign to a manager or committee member of this society';
      end if;
      update tickets set status = 'assigned', assigned_to = p_assignee, updated_at = now() where id = p_ticket returning * into t;
      perform ticket_event(p_ticket, 'assigned to ' || coalesce((select full_name from profiles where id = p_assignee), 'a manager'));
    when 'start' then
      if not (v_manager or v_assignee) then raise exception 'only the assignee or the committee can start work'; end if;
      if t.status <> 'assigned' then raise exception 'cannot start a complaint that is %', t.status; end if;
      update tickets set status = 'in_progress', updated_at = now() where id = p_ticket returning * into t;
      perform ticket_event(p_ticket, 'work started');
    when 'resolve' then
      if not (v_manager or v_assignee) then raise exception 'only the assignee or the committee can resolve'; end if;
      if t.status not in ('assigned', 'in_progress', 'open', 'reopened') then raise exception 'cannot resolve a complaint that is %', t.status; end if;
      update tickets set status = 'resolved', resolved_at = now(), updated_at = now() where id = p_ticket returning * into t;
      perform ticket_event(p_ticket, 'resolved' || coalesce(': ' || nullif(trim(p_note), ''), ''));
    when 'close' then
      if not v_owner then raise exception 'only the resident who raised it can confirm it is fixed'; end if;
      if t.status <> 'resolved' then raise exception 'cannot close a complaint that is %', t.status; end if;
      if p_rating is not null and p_rating not between 1 and 5 then raise exception 'rating must be 1 to 5'; end if;
      update tickets set status = 'closed', closed_at = now(), rating = p_rating, updated_at = now() where id = p_ticket returning * into t;
      perform ticket_event(p_ticket, 'confirmed fixed' || coalesce(' (' || p_rating || '/5)', ''));
    when 'reopen' then
      if not v_owner then raise exception 'only the resident who raised it can reopen it'; end if;
      if t.status <> 'resolved' then raise exception 'cannot reopen a complaint that is %', t.status; end if;
      if coalesce(trim(p_note), '') = '' then raise exception 'say what is still wrong'; end if;
      select sla_hours into v_hours from ticket_categories where id = t.category_id;
      update tickets set status = 'reopened', resolved_at = null, escalation_level = 0,
                         sla_due_at = now() + make_interval(hours => coalesce(v_hours, 72)), updated_at = now()
       where id = p_ticket returning * into t;
      perform ticket_event(p_ticket, 'reopened: ' || trim(p_note));
    else
      raise exception 'unknown action %', p_action;
  end case;
  return t;
end $$;

-- Committee edits go through ticket_action too (the sprint-0 policy allowed any update).
drop policy manage_tickets on tickets;
create policy managers_read_tickets on tickets for select using (is_manager(society_id) or assigned_to = auth.uid());

-- Comments: people on the ticket only; events are written by ticket_action.
drop policy ticket_comments_rw on ticket_comments;
create policy read_ticket_comments on ticket_comments for select using (
  exists (select 1 from tickets t where t.id = ticket_id
          and (t.raised_by = auth.uid() or is_resident_of(t.unit_id) or is_manager(t.society_id) or t.assigned_to = auth.uid()))
);
create policy write_ticket_comments on ticket_comments for insert with check (
  author_id = auth.uid() and kind = 'comment'
  and exists (select 1 from tickets t where t.id = ticket_id and t.status <> 'closed'
              and (t.raised_by = auth.uid() or is_resident_of(t.unit_id) or is_manager(t.society_id) or t.assigned_to = auth.uid()))
);
alter publication supabase_realtime add table tickets;

-- ---------------------------------------------------------------------------
-- Ticket photos: ticket-photos/<society_id>/<ticket_id>/<n>.jpg
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('ticket-photos', 'ticket-photos', false, 524288, array['image/jpeg'])
on conflict (id) do nothing;

create function photo_ticket(p_name text) returns uuid language plpgsql immutable as $$
begin
  return (storage.foldername(p_name))[2]::uuid;
exception when invalid_text_representation then
  return null;
end $$;

create policy upload_ticket_photos on storage.objects for insert to authenticated with check (
  bucket_id = 'ticket-photos' and exists (
    select 1 from tickets t where t.id = photo_ticket(name) and t.society_id = photo_society(name)
      and t.raised_by = auth.uid())
);
create policy view_ticket_photos on storage.objects for select to authenticated using (
  bucket_id = 'ticket-photos' and exists (
    select 1 from tickets t where t.id = photo_ticket(name) and t.society_id = photo_society(name)
      and (t.raised_by = auth.uid() or is_resident_of(t.unit_id) or is_manager(t.society_id) or t.assigned_to = auth.uid()))
);

-- The resident who raised it attaches the uploaded photos (at most 3).
create function attach_ticket_photos(p_ticket uuid, p_paths text[]) returns void
language plpgsql security definer set search_path = public as $$
begin
  update tickets set photo_paths = (select array_agg(distinct p) from unnest(photo_paths || p_paths) p)
   where id = p_ticket and raised_by = auth.uid() and status = 'open'
     and not exists (select 1 from unnest(p_paths) p where photo_ticket(p) is distinct from p_ticket);
  if not found then
    raise exception 'complaint not found';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- Escalation (FR-HELP-02): past the deadline -> managers (level 1);
-- past it by as long again -> committee (level 2). The jobs function calls
-- this every 15 minutes and notifies the people returned.
-- ---------------------------------------------------------------------------
create function escalate_tickets(p_now timestamptz default now())
returns table (ticket_id uuid, ticket_no int, category text, unit_label text, level int, phones text[], tokens text[])
language plpgsql security definer set search_path = public as $$
begin
  return query
    with due as (
      select t.id, t.society_id, t.created_at, t.sla_due_at, t.escalation_level,
             case when p_now > t.sla_due_at + (t.sla_due_at - t.created_at) then 2 else 1 end as new_level
      from tickets t
      where t.status in ('open', 'assigned', 'in_progress', 'reopened') and t.sla_due_at < p_now
    ),
    raised as (
      update tickets x set escalation_level = d.new_level, updated_at = p_now
        from due d where x.id = d.id and d.new_level > d.escalation_level
      returning x.id, x.society_id, x.ticket_no, x.category, x.unit_id, x.escalation_level
    )
    select r.id, r.ticket_no, r.category, case when r.unit_id is null then null else unit_label(r.unit_id) end, r.escalation_level,
           array_agg(distinct coalesce(pr.phone, '+' || ltrim(au.phone, '+'))),
           coalesce(array_agg(distinct pt.token) filter (where pt.token is not null), '{}')
    from raised r
    join memberships m on m.society_id = r.society_id and m.status = 'active'
      and m.role = any (case when r.escalation_level = 1 then array['manager']::member_role[]
                             else array['committee', 'admin']::member_role[] end)
    join auth.users au on au.id = m.user_id
    left join profiles pr on pr.id = m.user_id
    left join push_tokens pt on pt.user_id = m.user_id
    group by r.id, r.ticket_no, r.category, r.unit_id, r.escalation_level;
end $$;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function notice_stats(uuid) from public, anon, authenticated;
revoke execute on function notice_targets(uuid) from public, anon, authenticated;
revoke execute on function ticket_action(uuid, text, text, uuid, int) from public, anon, authenticated;
revoke execute on function attach_ticket_photos(uuid, text[]) from public, anon, authenticated;
revoke execute on function escalate_tickets(timestamptz) from public, anon, authenticated;

grant execute on function notice_stats(uuid) to authenticated;
grant execute on function ticket_action(uuid, text, text, uuid, int) to authenticated;
grant execute on function attach_ticket_photos(uuid, text[]) to authenticated;
grant execute on function notice_targets(uuid) to service_role;
grant execute on function escalate_tickets(timestamptz) to service_role;
