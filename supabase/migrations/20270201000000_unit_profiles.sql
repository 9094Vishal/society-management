-- Sprint 2: invites by SMS, flat profiles, residents managing their flat,
-- committee approval, and the opt-in resident directory.
-- FR-SET-04, FR-RES-01/02/03.

-- ---------------------------------------------------------------------------
-- Integrity: a row's flat must belong to the row's society. Without this, a
-- resident could file a guest pass for their own flat under another
-- society's id, and it would appear at that society's gate.
-- ---------------------------------------------------------------------------
alter table units add constraint units_id_society_key unique (id, society_id);

alter table memberships add constraint memberships_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade;
alter table member_invites add constraint member_invites_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade;
alter table visitor_passes add constraint visitor_passes_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade;
alter table visits add constraint visits_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete set null (unit_id);
alter table invoices add constraint invoices_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete restrict;
alter table payments add constraint payments_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete restrict;
alter table tickets add constraint tickets_unit_society_fk
  foreign key (unit_id, society_id) references units (id, society_id) on delete set null (unit_id);

-- ---------------------------------------------------------------------------
-- Settings and new columns
-- ---------------------------------------------------------------------------
-- FR-RES-02: when on, people residents add wait for the committee.
alter table societies add column require_member_approval boolean not null default false;

-- 'awaiting_approval' is only used inside function bodies below: Postgres
-- does not allow a new enum value to be used in the same transaction.
alter type invite_status add value if not exists 'awaiting_approval' before 'pending';

alter table member_invites
  add column sent_at timestamptz,
  add column send_count int not null default 0,
  add column last_send_error text;

-- FR-RES-03: listed = name and flat visible to neighbours; phone is a separate choice.
alter table memberships add column show_phone boolean not null default false;
alter table memberships add constraint memberships_phone_needs_listing
  check (not show_phone or directory_visible);

-- ---------------------------------------------------------------------------
-- Flat profile: vehicles and pets (FR-RES-01). Documents come with storage
-- in a later sprint; parking inventory is Phase 2 (FR-PARK-01).
-- ---------------------------------------------------------------------------
create type vehicle_kind as enum ('car', 'two_wheeler', 'other');

create table vehicles (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null,
  -- Stored without spaces or dashes, upper case: MH12AB1234, or BH series 22BH1234AA.
  number text not null check (number ~ '^([A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}|[0-9]{2}BH[0-9]{4}[A-Z]{1,2})$'),
  kind vehicle_kind not null default 'car',
  make_model text,
  colour text,
  parking_slot text,
  created_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade,
  unique (society_id, number)
);
create index on vehicles (unit_id);

create table pets (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null,
  name text not null,
  species text not null default 'dog',
  breed text,
  created_at timestamptz not null default now(),
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade
);
create index on pets (unit_id);

alter table vehicles enable row level security;
alter table pets enable row level security;

-- Residents manage their own flat; the committee sees and fixes everything;
-- guards read vehicle numbers for the gate (FR-GATE-08).
create policy flat_vehicles on vehicles for all
  using (is_resident_of(unit_id) or is_manager(society_id))
  with check (is_resident_of(unit_id) or is_manager(society_id));
create policy guard_reads_vehicles on vehicles for select using (is_guard(society_id));
create policy flat_pets on pets for all
  using (is_resident_of(unit_id) or is_manager(society_id))
  with check (is_resident_of(unit_id) or is_manager(society_id));

-- People in the same flat can see each other's memberships and invites.
create policy flatmates_memberships on memberships for select using (is_resident_of(unit_id));
create policy flatmates_invites on member_invites for select using (is_resident_of(unit_id));

create trigger vehicles_audit after insert or update or delete on vehicles
  for each row execute function write_audit();

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------
-- The caller's role in a flat, or null. Owners outrank tenants outrank family.
create function my_role_in(p_unit uuid) returns member_role
language sql stable security definer set search_path = public as $$
  select m.role from memberships m
  where m.unit_id = p_unit and m.user_id = auth.uid() and m.status = 'active'
    and m.role in ('owner', 'tenant', 'family')
  order by array_position(array['owner', 'tenant', 'family']::member_role[], m.role)
  limit 1;
$$;
revoke execute on function my_role_in(uuid) from public, anon, authenticated;

create function unit_label(p_unit uuid) returns text
language sql stable security definer set search_path = public as $$
  select coalesce(b.name || '-', '') || u.number from units u left join blocks b on b.id = u.block_id where u.id = p_unit;
$$;
revoke execute on function unit_label(uuid) from public, anon, authenticated;

-- Who may add or remove whom in a flat (FR-RES-02):
--   committee/manager/admin: anyone; owner: tenants and family; tenant: family.
create function can_manage_person(p_unit uuid, p_society uuid, p_role member_role) returns boolean
language sql stable security definer set search_path = public as $$
  select is_manager(p_society) or case my_role_in(p_unit)
    when 'owner' then p_role in ('tenant', 'family')
    when 'tenant' then p_role = 'family'
    else false
  end;
$$;
revoke execute on function can_manage_person(uuid, uuid, member_role) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Residents add, cancel and remove people (FR-RES-02)
-- ---------------------------------------------------------------------------
create function invite_member(p_unit uuid, p_phone text, p_name text, p_role member_role)
returns member_invites
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  v_inv member_invites;
  v_status invite_status := 'pending';
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null then
    raise exception 'flat not found';
  end if;
  if p_role not in ('owner', 'tenant', 'family') then
    raise exception 'only owners, tenants and family can be added to a flat';
  end if;
  if not can_manage_person(p_unit, v_society, p_role) then
    raise exception 'you cannot add a % to this flat', p_role;
  end if;
  if p_phone !~ '^\+91[6-9][0-9]{9}$' then
    raise exception '% is not a valid Indian mobile number', p_phone;
  end if;
  if exists (
    select 1 from memberships m join auth.users u on u.id = m.user_id
    where m.unit_id = p_unit and m.role = p_role and m.status = 'active'
      and '+' || ltrim(u.phone, '+') = p_phone
  ) then
    raise exception 'this person is already a % of this flat', p_role;
  end if;

  -- Same person, flat and role already invited: return that invite.
  select * into v_inv from member_invites
  where unit_id = p_unit and phone = p_phone and role = p_role and status in ('pending', 'awaiting_approval');
  if found then
    return v_inv;
  end if;

  if not is_manager(v_society) and (select require_member_approval from societies where id = v_society) then
    v_status := 'awaiting_approval';
  end if;

  insert into member_invites (society_id, unit_id, phone, full_name, role, status)
  values (v_society, p_unit, p_phone, nullif(trim(p_name), ''), p_role, v_status)
  returning * into v_inv;
  return v_inv;
end $$;

create function cancel_invite(p_invite uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v member_invites;
begin
  select * into v from member_invites where id = p_invite and status in ('pending', 'awaiting_approval');
  if not found or not (can_manage_person(v.unit_id, v.society_id, v.role) or v.invited_by = auth.uid()) then
    raise exception 'invite not found, already used, or not yours to cancel';
  end if;
  update member_invites set status = 'cancelled' where id = p_invite;
end $$;

-- Committee approves or turns down people residents added.
create function review_invite(p_invite uuid, p_approve boolean) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
begin
  select society_id into v_society from member_invites where id = p_invite and status = 'awaiting_approval';
  if v_society is null or not is_manager(v_society) then
    raise exception 'invite not found, already reviewed, or not your society';
  end if;
  update member_invites set status = case when p_approve then 'pending' else 'cancelled' end::invite_status
  where id = p_invite;
end $$;

-- Removes someone from a flat. Anyone can remove themselves.
create function remove_member(p_membership uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v memberships;
begin
  select * into v from memberships where id = p_membership and status = 'active' and unit_id is not null;
  if not found or not (v.user_id = auth.uid() or can_manage_person(v.unit_id, v.society_id, v.role)) then
    raise exception 'member not found or not yours to remove';
  end if;
  update memberships set status = 'removed', directory_visible = false, show_phone = false where id = p_membership;
end $$;

-- People in a flat and the invites waiting for them, for the "My flat" screen.
create function unit_people(p_unit uuid)
returns table (kind text, id uuid, full_name text, phone text, role member_role, status text, is_me boolean, can_remove boolean)
language plpgsql stable security definer set search_path = public as $$
declare
  v_society uuid;
begin
  select society_id into v_society from units where units.id = p_unit;
  if v_society is null or not (is_resident_of(p_unit) or is_manager(v_society)) then
    raise exception 'not your flat';
  end if;
  return query
    select 'member', m.id, p.full_name, coalesce(p.phone, '+' || ltrim(au.phone, '+')), m.role, 'active',
           m.user_id = auth.uid(), m.user_id = auth.uid() or can_manage_person(p_unit, v_society, m.role)
    from memberships m
    join auth.users au on au.id = m.user_id
    left join profiles p on p.id = m.user_id
    where m.unit_id = p_unit and m.status = 'active'
    union all
    select 'invite', i.id, i.full_name, i.phone, i.role, i.status::text,
           false, can_manage_person(p_unit, v_society, i.role) or i.invited_by = auth.uid()
    from member_invites i
    where i.unit_id = p_unit and i.status in ('pending', 'awaiting_approval')
    order by 1 desc, 5, 3;
end $$;

-- ---------------------------------------------------------------------------
-- Opt-in directory (FR-RES-03). Off by default; each person chooses.
-- ---------------------------------------------------------------------------
create function set_directory_visibility(p_membership uuid, p_listed boolean, p_show_phone boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  update memberships
     set directory_visible = p_listed, show_phone = p_listed and p_show_phone
   where id = p_membership and user_id = auth.uid() and status = 'active';
  if not found then
    raise exception 'membership not found';
  end if;
end $$;

create function society_directory(p_society uuid)
returns table (membership_id uuid, full_name text, unit_label text, role member_role, phone text)
language plpgsql stable security definer set search_path = public as $$
begin
  if not (has_role(p_society, array['owner', 'tenant', 'family']::member_role[]) or is_manager(p_society)) then
    raise exception 'only residents can see the directory';
  end if;
  return query
    select m.id, coalesce(p.full_name, ''), unit_label(m.unit_id), m.role,
           case when m.show_phone then coalesce(p.phone, '+' || ltrim(au.phone, '+')) end
    from memberships m
    join auth.users au on au.id = m.user_id
    left join profiles p on p.id = m.user_id
    where m.society_id = p_society and m.status = 'active' and m.directory_visible
      and m.role in ('owner', 'tenant', 'family')
    order by 3, 2;
end $$;

-- ---------------------------------------------------------------------------
-- Invites by SMS (FR-SET-04). The send-invites Edge Function calls this with
-- the manager's own login, so RLS-level checks apply. It picks the invites
-- to send, marks them sent, and returns the message for each.
--   p_invite_ids null: every invite never sent. Given: those, as reminders.
--   Limits: one SMS per invite per 24 hours, three in total.
-- ---------------------------------------------------------------------------
create function invites_to_send(p_society uuid, p_link text, p_invite_ids uuid[] default null)
returns table (invite_id uuid, phone text, full_name text, society_name text, flat text, message text)
language plpgsql security definer set search_path = public as $$
declare
  v_name text;
begin
  if not is_manager(p_society) then
    raise exception 'only the committee or manager can send invites';
  end if;
  select name into v_name from societies where id = p_society;
  return query
    with picked as (
      update member_invites i
         set sent_at = now(), send_count = i.send_count + 1, last_send_error = null
       where i.society_id = p_society and i.status = 'pending'
         and i.send_count < 3
         and (i.sent_at is null or i.sent_at < now() - interval '24 hours')
         and (case when p_invite_ids is null then i.sent_at is null else i.id = any (p_invite_ids) end)
      returning i.id, i.phone, i.full_name, i.unit_id
    )
    select picked.id, picked.phone, picked.full_name, v_name, unit_label(picked.unit_id),
           concat_ws(' ',
             case when picked.full_name is not null then 'Dear ' || picked.full_name || ',' end,
             v_name, 'has added you to Aangan for flat', unit_label(picked.unit_id) || '.',
             'Download the app and log in with this mobile number:', p_link)
    from picked;
end $$;

-- The Edge Function reports failures with the service role.
create function record_invite_send_error(p_invite uuid, p_error text) returns void
language sql security definer set search_path = public as $$
  update member_invites set last_send_error = left(p_error, 500) where id = p_invite;
$$;

-- ---------------------------------------------------------------------------
-- claim_invites now also fills in the person's profile from the invite.
-- ---------------------------------------------------------------------------
create or replace function claim_invites() returns int
language plpgsql security definer set search_path = public as $$
declare
  v_phone text;
  v_count int;
begin
  select phone into v_phone from auth.users where id = auth.uid();
  if v_phone is null or v_phone = '' then
    return 0;
  end if;
  v_phone := '+' || ltrim(v_phone, '+'); -- Supabase stores auth phones without the +

  insert into profiles (id, phone, full_name)
  values (auth.uid(), v_phone,
          (select full_name from member_invites where phone = v_phone and status = 'pending' and full_name is not null
           order by created_at desc limit 1))
  on conflict (id) do update set
    phone = excluded.phone,
    full_name = coalesce(profiles.full_name, excluded.full_name);

  with claimed as (
    update member_invites
       set status = 'claimed', claimed_by = auth.uid(), claimed_at = now()
     where phone = v_phone and status = 'pending'
    returning society_id, unit_id, role
  )
  insert into memberships (society_id, unit_id, user_id, role, status)
  select society_id, unit_id, auth.uid(), role, 'active' from claimed
  on conflict (society_id, unit_id, user_id, role) do update set status = 'active';

  get diagnostics v_count = row_count;
  return v_count;
end $$;

-- ---------------------------------------------------------------------------
-- Roster: add invite delivery and approval counts (FR-SET-04 "activation
-- tracked per unit"). New columns go at the end so the view can be replaced.
-- ---------------------------------------------------------------------------
create or replace view unit_roster with (security_invoker = true) as
select u.id, u.society_id, b.name as block, u.number, u.floor, u.carpet_area_sqft, u.unit_type,
       (select string_agg(coalesce(i.full_name, i.phone), ', ' order by i.created_at)
          from member_invites i where i.unit_id = u.id and i.role = 'owner' and i.status <> 'cancelled') as owners,
       (select string_agg(coalesce(i.full_name, i.phone), ', ' order by i.created_at)
          from member_invites i where i.unit_id = u.id and i.role = 'tenant' and i.status <> 'cancelled') as tenants,
       (select count(*) from member_invites i where i.unit_id = u.id and i.status = 'pending') as pending_invites,
       (select count(*) from memberships m where m.unit_id = u.id and m.status = 'active') as active_members,
       (select count(*) from member_invites i where i.unit_id = u.id and i.status = 'pending' and i.sent_at is null) as unsent_invites,
       (select count(*) from member_invites i where i.unit_id = u.id and i.status::text = 'awaiting_approval') as awaiting_approval
from units u
left join blocks b on b.id = u.block_id;

-- People residents added who are waiting for the committee.
create view invites_awaiting_approval with (security_invoker = true) as
select i.id, i.society_id, coalesce(b.name || '-', '') || u.number as unit_label, i.full_name, i.phone, i.role,
       p.full_name as invited_by_name, i.created_at
from member_invites i
join units u on u.id = i.unit_id
left join blocks b on b.id = u.block_id
left join profiles p on p.id = i.invited_by
where i.status::text = 'awaiting_approval';

-- ---------------------------------------------------------------------------
-- Function access. Supabase grants new functions to everyone; lock them down.
-- ---------------------------------------------------------------------------
revoke execute on function invite_member(uuid, text, text, member_role) from public, anon, authenticated;
revoke execute on function cancel_invite(uuid) from public, anon, authenticated;
revoke execute on function review_invite(uuid, boolean) from public, anon, authenticated;
revoke execute on function remove_member(uuid) from public, anon, authenticated;
revoke execute on function unit_people(uuid) from public, anon, authenticated;
revoke execute on function set_directory_visibility(uuid, boolean, boolean) from public, anon, authenticated;
revoke execute on function society_directory(uuid) from public, anon, authenticated;
revoke execute on function invites_to_send(uuid, text, uuid[]) from public, anon, authenticated;
revoke execute on function record_invite_send_error(uuid, text) from public, anon, authenticated;
revoke execute on function claim_invites() from public, anon, authenticated;

grant execute on function invite_member(uuid, text, text, member_role) to authenticated;
grant execute on function cancel_invite(uuid) to authenticated;
grant execute on function review_invite(uuid, boolean) to authenticated;
grant execute on function remove_member(uuid) to authenticated;
grant execute on function unit_people(uuid) to authenticated;
grant execute on function set_directory_visibility(uuid, boolean, boolean) to authenticated;
grant execute on function society_directory(uuid) to authenticated;
grant execute on function invites_to_send(uuid, text, uuid[]) to authenticated;
grant execute on function claim_invites() to authenticated;
grant execute on function record_invite_send_error(uuid, text) to service_role;
