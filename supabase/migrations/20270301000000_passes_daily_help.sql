-- Sprint 4: pre-approval codes, delivery rules and parcels, daily help,
-- and gate actions that work offline.
-- FR-GATE-01, FR-GATE-03, FR-GATE-04, FR-GATE-06, NFR-05.
--
-- Offline rule used throughout: every gate action from the guard's device
-- carries a client id (made on the device) and the time it really happened.
-- The server records each client id once in gate_ops, so retries after the
-- network returns never create duplicates.

-- ---------------------------------------------------------------------------
-- Columns and types
-- ---------------------------------------------------------------------------
alter table visits drop constraint visits_decision_channel_check;
alter table visits add constraint visits_decision_channel_check
  check (decision_channel in ('app', 'guard_call', 'pre_approved', 'household_rule', 'staff_code'));

alter table visits
  add column over_limit boolean not null default false, -- a pass used more times than allowed (two gates offline)
  add column collected_at timestamptz,                   -- parcel left at the gate, then handed over
  add column staff_id uuid;

-- FR-GATE-03: what happens to deliveries for this flat.
alter table units add column delivery_rule text not null default 'ask'
  check (delivery_rule in ('ask', 'leave_at_gate', 'allow_in'));

-- Recurring passes may have no use limit.
alter table visitor_passes alter column max_uses drop not null;

-- One row per processed device action.
create table gate_ops (
  client_id uuid primary key,
  society_id uuid not null references societies on delete cascade,
  visit_id uuid references visits on delete set null,
  kind text not null,
  processed_at timestamptz not null default now()
);
alter table gate_ops enable row level security; -- no policies: functions only

-- ---------------------------------------------------------------------------
-- Daily help (FR-GATE-04). No Aadhaar numbers: police verification is a
-- status the committee sets after seeing the documents.
-- ---------------------------------------------------------------------------
create type police_verification as enum ('not_submitted', 'submitted', 'verified', 'rejected');

create table staff (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  full_name text not null,
  phone text check (phone ~ '^\+91[6-9][0-9]{9}$'),
  service text not null default 'maid' check (service in ('maid', 'cook', 'driver', 'nanny', 'car_cleaner', 'other')),
  entry_code text not null check (entry_code ~ '^[0-9]{6}$'),
  photo_path text,
  police_verification police_verification not null default 'not_submitted',
  verified_by uuid references auth.users,
  verified_at timestamptz,
  active boolean not null default true,
  created_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  unique (society_id, entry_code),
  unique (id, society_id)
);
create unique index staff_phone_per_society on staff (society_id, phone) where phone is not null;

create table staff_units (
  staff_id uuid not null,
  unit_id uuid not null,
  society_id uuid not null,
  added_at timestamptz not null default now(),
  primary key (staff_id, unit_id),
  foreign key (staff_id, society_id) references staff (id, society_id) on delete cascade,
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade
);
create index on staff_units (unit_id);

alter table visits add constraint visits_staff_society_fk
  foreign key (staff_id, society_id) references staff (id, society_id) on delete set null (staff_id);
create index on visits (staff_id) where staff_id is not null;

alter table staff enable row level security;
alter table staff_units enable row level security;

-- Guards and the committee see all staff; households see the staff they employ.
create function employs(p_staff uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from staff_units su where su.staff_id = p_staff and is_resident_of(su.unit_id));
$$;
revoke execute on function employs(uuid) from public, anon;
grant execute on function employs(uuid) to authenticated;

create policy read_staff on staff for select
  using (is_guard(society_id) or is_manager(society_id) or employs(id));
create policy read_staff_units on staff_units for select
  using (is_resident_of(unit_id) or is_guard(society_id) or is_manager(society_id));
-- Attendance: households see their staff's entries and exits.
create policy employers_read_staff_visits on visits for select
  using (staff_id is not null and employs(staff_id));

create trigger staff_audit after insert or update or delete on staff
  for each row execute function write_audit();

-- ---------------------------------------------------------------------------
-- Entry codes: six digits, unique among a society's live passes and staff,
-- so one keypad serves both.
-- ---------------------------------------------------------------------------
create function new_entry_code(p_society uuid) returns text
language plpgsql volatile security definer set search_path = public as $$
declare
  v_code text;
begin
  for i in 1..50 loop
    v_code := lpad((floor(random() * 1000000))::int::text, 6, '0');
    if not exists (select 1 from staff where society_id = p_society and entry_code = v_code)
       and not exists (select 1 from visitor_passes where society_id = p_society and code = v_code
                       and revoked_at is null and valid_until > now() - interval '1 day') then
      return v_code;
    end if;
  end loop;
  raise exception 'could not find a free entry code';
end $$;

-- ---------------------------------------------------------------------------
-- Pre-approval passes (FR-GATE-01). Residents create them through
-- create_pass only, so codes are always unique.
-- ---------------------------------------------------------------------------
drop policy resident_passes on visitor_passes;
create policy resident_reads_passes on visitor_passes for select using (is_resident_of(unit_id));

create function create_pass(
  p_unit uuid, p_guest_name text, p_guest_phone text, p_kind visit_kind,
  p_valid_from timestamptz, p_valid_until timestamptz, p_max_uses int
) returns visitor_passes
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  v visitor_passes;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not is_resident_of(p_unit) then
    raise exception 'you can only pre-approve guests for your own flat';
  end if;
  if coalesce(trim(p_guest_name), '') = '' then
    raise exception 'guest name is required';
  end if;
  if p_guest_phone is not null and p_guest_phone !~ '^\+91[6-9][0-9]{9}$' then
    raise exception '% is not a valid Indian mobile number', p_guest_phone;
  end if;
  if p_valid_until <= p_valid_from or p_valid_until <= now() then
    raise exception 'the pass must end after it starts, and in the future';
  end if;
  if p_valid_until - p_valid_from > interval '90 days' then
    raise exception 'a pass can last at most 90 days';
  end if;
  if p_max_uses is not null and (p_max_uses < 1 or p_max_uses > 1000) then
    raise exception 'uses must be between 1 and 1000';
  end if;

  insert into visitor_passes (society_id, unit_id, kind, guest_name, guest_phone, code, valid_from, valid_until, max_uses)
  values (v_society, p_unit, p_kind, trim(p_guest_name), p_guest_phone, new_entry_code(v_society),
          p_valid_from, p_valid_until, p_max_uses)
  returning * into v;
  return v;
end $$;

create function revoke_pass(p_pass uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  update visitor_passes set revoked_at = now()
   where id = p_pass and revoked_at is null
     and (is_resident_of(unit_id) or is_manager(society_id));
  if not found then
    raise exception 'pass not found or already cancelled';
  end if;
end $$;

-- Checks a device-reported time: not in the future (5 min clock slack), not
-- older than 24 hours (NFR-05 asks for 8 hours offline).
create function check_gate_time(p_at timestamptz) returns void
language plpgsql immutable as $$
begin
  if p_at > now() + interval '5 minutes' or p_at < now() - interval '24 hours' then
    raise exception 'entry time % is out of range', p_at;
  end if;
end $$;

-- Guard accepts a pass code. Online, a used-up code is refused. When the
-- guard's device recorded the entry offline, the entry is kept even if
-- another gate used the last use meanwhile, and marked over_limit.
create function use_pass(
  p_society uuid, p_code text, p_client_id uuid,
  p_at timestamptz default now(), p_recorded_offline boolean default false, p_gate uuid default null
) returns visits
language plpgsql security definer set search_path = public as $$
declare
  v_op gate_ops;
  p visitor_passes;
  v visits;
  v_over boolean;
begin
  if not is_guard(p_society) then
    raise exception 'only guards of this society can accept codes';
  end if;
  select * into v_op from gate_ops where client_id = p_client_id;
  if found then
    select * into v from visits where id = v_op.visit_id;
    return v;
  end if;
  perform check_gate_time(p_at);

  select * into p from visitor_passes
   where society_id = p_society and code = p_code
     and valid_from <= p_at and valid_until >= p_at
     and (revoked_at is null or revoked_at > p_at)
   order by created_at desc limit 1
   for update;
  if not found then
    raise exception 'code % is not valid now', p_code;
  end if;
  v_over := p.max_uses is not null and p.uses >= p.max_uses;
  if v_over and not p_recorded_offline then
    raise exception 'code % has already been used', p_code;
  end if;

  update visitor_passes set uses = uses + 1 where id = p.id;
  insert into visits (id, client_id, society_id, unit_id, gate_id, pass_id, kind, visitor_name, visitor_phone,
                      status, decision_channel, decided_at, entered_at, created_at, logged_by, over_limit)
  values (p_client_id, p_client_id, p_society, p.unit_id, p_gate, p.id, p.kind, p.guest_name, p.guest_phone,
          'inside', 'pre_approved', p_at, p_at, p_at, auth.uid(), v_over)
  returning * into v;
  insert into gate_ops (client_id, society_id, visit_id, kind) values (p_client_id, p_society, v.id, 'use_pass');
  return v;
end $$;

-- ---------------------------------------------------------------------------
-- Daily help: households add their staff; the committee verifies.
-- ---------------------------------------------------------------------------
create function add_daily_help(p_unit uuid, p_name text, p_phone text, p_service text) returns staff
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  s staff;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not (is_resident_of(p_unit) or is_manager(v_society)) then
    raise exception 'you can only add staff for your own flat';
  end if;
  if p_phone is not null and p_phone !~ '^\+91[6-9][0-9]{9}$' then
    raise exception '% is not a valid Indian mobile number', p_phone;
  end if;
  -- The same person working for several flats is one record with one code.
  if p_phone is not null then
    select * into s from staff where society_id = v_society and phone = p_phone;
  end if;
  if s.id is null then
    if coalesce(trim(p_name), '') = '' then
      raise exception 'name is required';
    end if;
    insert into staff (society_id, full_name, phone, service, entry_code)
    values (v_society, trim(p_name), p_phone, coalesce(p_service, 'other'), new_entry_code(v_society))
    returning * into s;
  elsif not s.active then
    update staff set active = true where id = s.id returning * into s;
  end if;
  insert into staff_units (staff_id, unit_id, society_id) values (s.id, p_unit, v_society)
  on conflict do nothing;
  return s;
end $$;

create function remove_daily_help(p_staff uuid, p_unit uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
begin
  select society_id into v_society from staff where id = p_staff;
  if v_society is null or not (is_resident_of(p_unit) or is_manager(v_society)) then
    raise exception 'staff not found for your flat';
  end if;
  delete from staff_units where staff_id = p_staff and unit_id = p_unit;
  -- Nobody employs them any more: their code stops working.
  update staff set active = false
   where id = p_staff and not exists (select 1 from staff_units where staff_id = p_staff);
end $$;

create function set_police_verification(p_staff uuid, p_status police_verification) returns void
language plpgsql security definer set search_path = public as $$
begin
  update staff set police_verification = p_status, verified_by = auth.uid(), verified_at = now()
   where id = p_staff and is_manager(society_id);
  if not found then
    raise exception 'staff not found in your society';
  end if;
end $$;

create function set_staff_photo(p_staff uuid, p_path text) returns void
language plpgsql security definer set search_path = public as $$
begin
  update staff set photo_path = p_path
   where id = p_staff and (is_guard(society_id) or is_manager(society_id))
     and photo_society(p_path) = society_id;
  if not found then
    raise exception 'staff not found in your society';
  end if;
end $$;

-- Staff check in or out with their code. Offline-safe like use_pass.
create function staff_check(
  p_society uuid, p_code text, p_direction text, p_client_id uuid, p_at timestamptz default now()
) returns visits
language plpgsql security definer set search_path = public as $$
declare
  v_op gate_ops;
  s staff;
  v visits;
begin
  if not is_guard(p_society) then
    raise exception 'only guards of this society can check staff in or out';
  end if;
  if p_direction not in ('in', 'out') then
    raise exception 'direction must be in or out';
  end if;
  select * into v_op from gate_ops where client_id = p_client_id;
  if found then
    select * into v from visits where id = v_op.visit_id;
    return v;
  end if;
  perform check_gate_time(p_at);

  select * into s from staff where society_id = p_society and entry_code = p_code and active;
  if not found then
    raise exception 'code % is not valid now', p_code;
  end if;

  if p_direction = 'out' then
    update visits set status = 'exited', exited_at = p_at
     where id = (select id from visits where staff_id = s.id and status = 'inside' and entered_at <= p_at
                 order by entered_at desc limit 1)
    returning * into v;
  end if;
  if v.id is null then
    -- Checking in; or checking out with no recorded entry (still worth recording).
    insert into visits (id, client_id, society_id, staff_id, kind, visitor_name, visitor_phone, status, decision_channel,
                        decided_at, entered_at, exited_at, created_at, logged_by)
    values (p_client_id, p_client_id, p_society, s.id, 'daily_help', s.full_name, s.phone,
            case when p_direction = 'in' then 'inside' else 'exited' end::visit_status, 'staff_code',
            p_at, case when p_direction = 'in' then p_at end, case when p_direction = 'out' then p_at end, p_at, auth.uid())
    returning * into v;
  end if;
  insert into gate_ops (client_id, society_id, visit_id, kind) values (p_client_id, p_society, v.id, 'staff_' || p_direction);
  return v;
end $$;

-- ---------------------------------------------------------------------------
-- Deliveries (FR-GATE-03). A household rule can answer for the resident.
-- Walk-ins logged by guards always start from the flat's rule (or pending);
-- a guard cannot insert a visit already approved.
-- ---------------------------------------------------------------------------
create function set_delivery_rule(p_unit uuid, p_rule text) returns void
language plpgsql security definer set search_path = public as $$
begin
  -- coalesce: for someone outside the flat my_role_in is null, and
  -- "not (null or false)" is null, which would NOT raise.
  if not coalesce(my_role_in(p_unit) in ('owner', 'tenant')
                  or is_manager((select society_id from units where id = p_unit)), false) then
    raise exception 'only the owner or tenant can change delivery rules';
  end if;
  if p_rule not in ('ask', 'leave_at_gate', 'allow_in') then
    raise exception 'unknown delivery rule %', p_rule;
  end if;
  update units set delivery_rule = p_rule where id = p_unit;
end $$;

create function visits_apply_rules() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_rule text;
begin
  if new.pass_id is not null or new.staff_id is not null then
    return new; -- created by use_pass / staff_check
  end if;
  new.status := 'pending';
  new.decision_channel := null;
  new.decided_by := null;
  new.decided_at := null;
  if new.kind = 'delivery' and new.unit_id is not null then
    select delivery_rule into v_rule from units where id = new.unit_id;
    if v_rule in ('leave_at_gate', 'allow_in') then
      new.status := case v_rule when 'leave_at_gate' then 'left_at_gate' else 'approved' end;
      new.decision_channel := 'household_rule';
      new.decided_at := now();
    end if;
  end if;
  return new;
end $$;

create trigger visits_apply_rules before insert on visits
  for each row when (current_user in ('authenticated', 'anon'))
  execute function visits_apply_rules();

drop policy guard_logs_visits on visits;
create policy guard_logs_visits on visits for insert with check (
  is_guard(society_id) and logged_by = auth.uid() and pass_id is null and staff_id is null
  and entered_at is null and exited_at is null and collected_at is null and not over_limit
);

-- Guard actions, now idempotent (a retried action that already happened
-- returns the visit) and with parcel hand-over.
create or replace function guard_visit_action(p_visit uuid, p_action text)
returns visits language plpgsql security definer set search_path = public as $$
declare
  v visits;
  v_from visit_status;
  v_to visit_status;
begin
  select * into v from visits where id = p_visit for update;
  if not found or not is_guard(v.society_id) then
    raise exception 'visit not found at your gate';
  end if;

  if p_action = 'parcel_collected' then
    if v.status <> 'left_at_gate' then
      raise exception 'only parcels left at the gate can be handed over';
    end if;
    if v.collected_at is null then
      update visits set collected_at = now() where id = p_visit returning * into v;
    end if;
    return v;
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
  if v.status = v_to then
    return v; -- already done (a retry from an offline queue)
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
-- What a guard device keeps for offline use: live passes and active staff.
-- ---------------------------------------------------------------------------
create function gate_offline_snapshot(p_society uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not is_guard(p_society) then
    raise exception 'only guards of this society can download gate data';
  end if;
  return jsonb_build_object(
    'taken_at', now(),
    'passes', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id, 'code', p.code, 'unit_id', p.unit_id, 'unit_label', unit_label(p.unit_id), 'guest_name', p.guest_name,
        'kind', p.kind, 'valid_from', p.valid_from, 'valid_until', p.valid_until,
        'max_uses', p.max_uses, 'uses', p.uses))
      from visitor_passes p
      where p.society_id = p_society and p.revoked_at is null
        and p.valid_until > now() and p.valid_from < now() + interval '1 day'
        and (p.max_uses is null or p.uses < p.max_uses)), '[]'),
    'staff', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', s.id, 'code', s.entry_code, 'full_name', s.full_name, 'service', s.service,
        'police_verification', s.police_verification, 'photo_path', s.photo_path,
        'units', (select coalesce(jsonb_agg(unit_label(su.unit_id) order by unit_label(su.unit_id)), '[]')
                  from staff_units su where su.staff_id = s.id),
        'inside', exists (select 1 from visits v where v.staff_id = s.id and v.status = 'inside')))
      from staff s where s.society_id = p_society and s.active), '[]')
  );
end $$;

-- ---------------------------------------------------------------------------
-- Staff photos: kept while the person works here (not purged at 90 days).
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('staff-photos', 'staff-photos', false, 524288, array['image/jpeg'])
on conflict (id) do nothing;

create policy upload_staff_photos on storage.objects for insert to authenticated with check (
  bucket_id = 'staff-photos' and (is_guard(photo_society(name)) or is_manager(photo_society(name)))
);
create policy view_staff_photos on storage.objects for select to authenticated using (
  bucket_id = 'staff-photos' and (
    is_guard(photo_society(name)) or is_manager(photo_society(name))
    or exists (select 1 from staff s where s.photo_path = name and employs(s.id))
  )
);

-- ---------------------------------------------------------------------------
-- Fix (sprint 2): an invite with no inviter made "invited_by = auth.uid()"
-- null, and "not (false or null)" is null, so anyone could cancel it.
-- ---------------------------------------------------------------------------
create or replace function cancel_invite(p_invite uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v member_invites;
begin
  select * into v from member_invites where id = p_invite and status in ('pending', 'awaiting_approval');
  if not found or not coalesce(can_manage_person(v.unit_id, v.society_id, v.role) or v.invited_by = auth.uid(), false) then
    raise exception 'invite not found, already used, or not yours to cancel';
  end if;
  update member_invites set status = 'cancelled' where id = p_invite;
end $$;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function new_entry_code(uuid) from public, anon, authenticated;
revoke execute on function check_gate_time(timestamptz) from public, anon, authenticated;
revoke execute on function visits_apply_rules() from public, anon, authenticated;
revoke execute on function create_pass(uuid, text, text, visit_kind, timestamptz, timestamptz, int) from public, anon, authenticated;
revoke execute on function revoke_pass(uuid) from public, anon, authenticated;
revoke execute on function use_pass(uuid, text, uuid, timestamptz, boolean, uuid) from public, anon, authenticated;
revoke execute on function add_daily_help(uuid, text, text, text) from public, anon, authenticated;
revoke execute on function remove_daily_help(uuid, uuid) from public, anon, authenticated;
revoke execute on function set_police_verification(uuid, police_verification) from public, anon, authenticated;
revoke execute on function set_staff_photo(uuid, text) from public, anon, authenticated;
revoke execute on function staff_check(uuid, text, text, uuid, timestamptz) from public, anon, authenticated;
revoke execute on function set_delivery_rule(uuid, text) from public, anon, authenticated;
revoke execute on function guard_visit_action(uuid, text) from public, anon, authenticated;
revoke execute on function gate_offline_snapshot(uuid) from public, anon, authenticated;

grant execute on function create_pass(uuid, text, text, visit_kind, timestamptz, timestamptz, int) to authenticated;
grant execute on function revoke_pass(uuid) to authenticated;
grant execute on function use_pass(uuid, text, uuid, timestamptz, boolean, uuid) to authenticated;
grant execute on function add_daily_help(uuid, text, text, text) to authenticated;
grant execute on function remove_daily_help(uuid, uuid) to authenticated;
grant execute on function set_police_verification(uuid, police_verification) to authenticated;
grant execute on function set_staff_photo(uuid, text) to authenticated;
grant execute on function staff_check(uuid, text, text, uuid, timestamptz) to authenticated;
grant execute on function set_delivery_rule(uuid, text) to authenticated;
grant execute on function guard_visit_action(uuid, text) to authenticated;
grant execute on function gate_offline_snapshot(uuid) to authenticated;
