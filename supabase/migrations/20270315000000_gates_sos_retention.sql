-- Sprint 5: gate rules, vehicle logs, SOS and alarms, retention per society,
-- and the SMS fallback for unanswered visitor requests.
-- FR-GATE-05, FR-GATE-07, FR-GATE-08, FR-GATE-09, NFR-06.

-- ---------------------------------------------------------------------------
-- Gates and their rules (FR-GATE-05)
-- ---------------------------------------------------------------------------
alter table gates
  add column allowed_kinds visit_kind[] not null default enum_range(null::visit_kind),
  add column allows_vehicles boolean not null default true,
  add column active boolean not null default true;
alter table gates add constraint gates_kind_check check (kind in ('main', 'pedestrian', 'service', 'vehicle'));
alter table gates add constraint gates_takes_someone check (cardinality(allowed_kinds) > 0);

create function check_gate_rules(p_gate uuid, p_society uuid, p_kind visit_kind, p_vehicle text) returns void
language plpgsql stable security definer set search_path = public as $$
declare
  g gates;
begin
  if p_gate is null then
    return;
  end if;
  select * into g from gates where id = p_gate and society_id = p_society;
  if not found then
    raise exception 'gate not found';
  end if;
  if not g.active then
    raise exception '% is closed', g.name;
  end if;
  if p_kind is not null and not (p_kind = any (g.allowed_kinds)) then
    raise exception '% does not take % visitors', g.name, p_kind;
  end if;
  if p_vehicle is not null and not g.allows_vehicles then
    raise exception '% does not take vehicles', g.name;
  end if;
end $$;
revoke execute on function check_gate_rules(uuid, uuid, visit_kind, text) from public, anon, authenticated;

create function visits_check_gate() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform check_gate_rules(new.gate_id, new.society_id, new.kind, new.vehicle_number);
  return new;
end $$;
revoke execute on function visits_check_gate() from public, anon, authenticated;
create trigger visits_check_gate before insert on visits
  for each row when (new.gate_id is not null) execute function visits_check_gate();

-- staff_check now records the gate (signature change, so drop and recreate).
drop function staff_check(uuid, text, text, uuid, timestamptz);
create function staff_check(
  p_society uuid, p_code text, p_direction text, p_client_id uuid,
  p_at timestamptz default now(), p_gate uuid default null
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
    insert into visits (id, client_id, society_id, gate_id, staff_id, kind, visitor_name, visitor_phone, status,
                        decision_channel, decided_at, entered_at, exited_at, created_at, logged_by)
    values (p_client_id, p_client_id, p_society, p_gate, s.id, 'daily_help', s.full_name, s.phone,
            case when p_direction = 'in' then 'inside' else 'exited' end::visit_status, 'staff_code',
            p_at, case when p_direction = 'in' then p_at end, case when p_direction = 'out' then p_at end, p_at, auth.uid())
    returning * into v;
  end if;
  insert into gate_ops (client_id, society_id, visit_id, kind) values (p_client_id, p_society, v.id, 'staff_' || p_direction);
  return v;
end $$;
revoke execute on function staff_check(uuid, text, text, uuid, timestamptz, uuid) from public, anon, authenticated;
grant execute on function staff_check(uuid, text, text, uuid, timestamptz, uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Vehicle logs (FR-GATE-08): residents' own vehicles and unknown vehicles.
-- Visitors' vehicles are on their visit (visits.vehicle_number).
-- ---------------------------------------------------------------------------
create table vehicle_logs (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  gate_id uuid,
  number text not null check (number ~ '^([A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}|[0-9]{2}BH[0-9]{4}[A-Z]{1,2})$'),
  unit_id uuid, -- set when it is a registered resident vehicle
  direction text not null check (direction in ('in', 'out')),
  at timestamptz not null,
  logged_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  foreign key (unit_id, society_id) references units (id, society_id) on delete set null (unit_id),
  foreign key (gate_id, society_id) references gates (id, society_id) on delete set null (gate_id)
);
create index on vehicle_logs (society_id, at desc);
create index on vehicle_logs (unit_id) where unit_id is not null;
alter table vehicle_logs enable row level security;
create policy read_vehicle_logs on vehicle_logs for select
  using (is_guard(society_id) or is_manager(society_id) or is_resident_of(unit_id));

alter table gate_ops add column vehicle_log_id uuid references vehicle_logs on delete set null;

create function log_vehicle(
  p_society uuid, p_number text, p_direction text, p_client_id uuid,
  p_at timestamptz default now(), p_gate uuid default null
) returns vehicle_logs
language plpgsql security definer set search_path = public as $$
declare
  v_op gate_ops;
  l vehicle_logs;
begin
  if not is_guard(p_society) then
    raise exception 'only guards of this society can log vehicles';
  end if;
  select * into v_op from gate_ops where client_id = p_client_id;
  if found then
    select * into l from vehicle_logs where id = v_op.vehicle_log_id;
    return l;
  end if;
  perform check_gate_time(p_at);
  perform check_gate_rules(p_gate, p_society, null, p_number);
  if p_direction not in ('in', 'out') then
    raise exception 'direction must be in or out';
  end if;

  insert into vehicle_logs (id, society_id, gate_id, number, unit_id, direction, at)
  values (p_client_id, p_society, p_gate, p_number,
          (select unit_id from vehicles where society_id = p_society and number = p_number),
          p_direction, p_at)
  returning * into l;
  insert into gate_ops (client_id, society_id, vehicle_log_id, kind) values (p_client_id, p_society, l.id, 'vehicle_' || p_direction);
  return l;
end $$;
revoke execute on function log_vehicle(uuid, text, text, uuid, timestamptz, uuid) from public, anon, authenticated;
grant execute on function log_vehicle(uuid, text, text, uuid, timestamptz, uuid) to authenticated;

-- The guard device also keeps gates and residents' vehicle numbers offline.
create or replace function gate_offline_snapshot(p_society uuid)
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
      from staff s where s.society_id = p_society and s.active), '[]'),
    'gates', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', g.id, 'name', g.name, 'kind', g.kind, 'allowed_kinds', to_jsonb(g.allowed_kinds),
        'allows_vehicles', g.allows_vehicles, 'active', g.active) order by g.name)
      from gates g where g.society_id = p_society), '[]'),
    'vehicles', coalesce((
      select jsonb_agg(jsonb_build_object('number', v.number, 'unit_label', unit_label(v.unit_id), 'kind', v.kind))
      from vehicles v where v.society_id = p_society), '[]')
  );
end $$;

-- ---------------------------------------------------------------------------
-- SOS and alarms (FR-GATE-07)
-- ---------------------------------------------------------------------------
create type alert_kind as enum ('sos', 'medical', 'fire', 'security');

create table alerts (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid,   -- a resident's SOS; null for a society-wide alarm raised at the gate
  gate_id uuid,
  kind alert_kind not null,
  note text,
  raised_by uuid not null default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  acknowledged_by uuid references auth.users,
  acknowledged_at timestamptz,
  resolved_by uuid references auth.users,
  resolved_at timestamptz,
  foreign key (unit_id, society_id) references units (id, society_id) on delete set null (unit_id),
  foreign key (gate_id, society_id) references gates (id, society_id) on delete set null (gate_id)
);
create index on alerts (society_id, created_at desc);
alter table alerts enable row level security;
-- Guards and the committee see every alert; a flat sees its own SOS; a
-- society-wide alarm (fire at the gate) is shown to everyone who lives there.
create policy read_alerts on alerts for select using (
  is_guard(society_id) or is_manager(society_id)
  or (unit_id is not null and is_resident_of(unit_id))
  or (unit_id is null and is_member(society_id))
);
create trigger alerts_audit after insert or update or delete on alerts
  for each row execute function write_audit();
alter publication supabase_realtime add table alerts;

-- Personal emergency contacts, told by SMS when this person raises an SOS.
create table emergency_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  full_name text not null,
  phone text not null check (phone ~ '^\+91[6-9][0-9]{9}$'),
  created_at timestamptz not null default now(),
  unique (user_id, phone)
);
alter table emergency_contacts enable row level security;
create policy own_contacts on emergency_contacts for all using (user_id = auth.uid()) with check (user_id = auth.uid());

create function limit_emergency_contacts() returns trigger language plpgsql as $$
begin
  if (select count(*) from emergency_contacts where user_id = new.user_id) >= 3 then
    raise exception 'at most 3 emergency contacts';
  end if;
  return new;
end $$;
create trigger emergency_contacts_limit before insert on emergency_contacts
  for each row execute function limit_emergency_contacts();

-- A resident raises an SOS for their flat. Pressing again while one is open
-- returns the open one rather than raising a new alarm.
create function raise_sos(p_unit uuid, p_kind alert_kind default 'sos', p_note text default null) returns alerts
language plpgsql security definer set search_path = public as $$
declare
  a alerts;
begin
  if not coalesce(is_resident_of(p_unit), false) then
    raise exception 'you can only raise an SOS for your own flat';
  end if;
  select * into a from alerts where unit_id = p_unit and kind = p_kind and resolved_at is null
    and created_at > now() - interval '30 minutes' order by created_at desc limit 1;
  if found then
    return a;
  end if;
  insert into alerts (society_id, unit_id, kind, note)
  values ((select society_id from units where id = p_unit), p_unit, p_kind, nullif(trim(p_note), ''))
  returning * into a;
  return a;
end $$;

-- A guard or the committee raises a society-wide alarm.
create function raise_alarm(p_society uuid, p_kind alert_kind, p_note text default null, p_gate uuid default null) returns alerts
language plpgsql security definer set search_path = public as $$
declare
  a alerts;
begin
  if not coalesce(is_guard(p_society) or is_manager(p_society), false) then
    raise exception 'only guards and the committee can raise an alarm';
  end if;
  insert into alerts (society_id, gate_id, kind, note) values (p_society, p_gate, p_kind, nullif(trim(p_note), ''))
  returning * into a;
  return a;
end $$;

create function acknowledge_alert(p_alert uuid) returns alerts
language plpgsql security definer set search_path = public as $$
declare
  a alerts;
begin
  update alerts set acknowledged_by = coalesce(acknowledged_by, auth.uid()), acknowledged_at = coalesce(acknowledged_at, now())
   where id = p_alert and coalesce(is_guard(society_id) or is_manager(society_id), false)
  returning * into a;
  if not found then
    raise exception 'alert not found';
  end if;
  return a;
end $$;

-- Guards and the committee close an alert; whoever raised it can call it off.
create function resolve_alert(p_alert uuid) returns alerts
language plpgsql security definer set search_path = public as $$
declare
  a alerts;
begin
  update alerts set resolved_by = coalesce(resolved_by, auth.uid()), resolved_at = coalesce(resolved_at, now())
   where id = p_alert
     and coalesce(is_guard(society_id) or is_manager(society_id) or raised_by = auth.uid(), false)
  returning * into a;
  if not found then
    raise exception 'alert not found';
  end if;
  return a;
end $$;

-- Who to tell about an alert (the notify-alert Edge Function, service role only):
--   'responder'  guards and committee (always)
--   'member'     everyone in the society (society-wide alarms only)
--   'contact'    the raiser's emergency contacts (SMS only)
create function alert_notification_targets(p_alert uuid)
returns table (reason text, phone text, tokens text[])
language sql stable security definer set search_path = public as $$
  with a as (select * from alerts where id = p_alert),
  people as (
    select distinct on (m.user_id) m.user_id,
           case when m.role in ('guard', 'manager', 'committee', 'admin') then 'responder' else 'member' end as reason
    from a join memberships m on m.society_id = a.society_id and m.status = 'active'
    where m.role in ('guard', 'manager', 'committee', 'admin') or a.unit_id is null
    order by m.user_id, case when m.role in ('guard', 'manager', 'committee', 'admin') then 0 else 1 end
  )
  select p.reason, coalesce(pr.phone, '+' || ltrim(au.phone, '+')),
         coalesce(array_agg(t.token) filter (where t.token is not null), '{}')
  from people p
  join auth.users au on au.id = p.user_id
  left join profiles pr on pr.id = p.user_id
  left join push_tokens t on t.user_id = p.user_id
  group by p.user_id, p.reason, pr.phone, au.phone
  union all
  select 'contact', c.phone, '{}'::text[]
  from a join emergency_contacts c on c.user_id = a.raised_by
  where a.unit_id is not null;
$$;

-- ---------------------------------------------------------------------------
-- Retention per society (FR-GATE-09, NFR-15). Photos at most 90 days; visit
-- records at most a year. Alerts are kept: they are security logs (NFR-14).
-- ---------------------------------------------------------------------------
alter table societies
  add column visit_retention_days int not null default 365 check (visit_retention_days between 30 and 365),
  add column photo_retention_days int not null default 90 check (photo_retention_days between 7 and 90);

-- Now returns the storage files to delete, so the jobs Edge Function can
-- remove the photos themselves, not just the links to them.
drop function purge_expired_gate_data();
create function purge_expired_gate_data() returns table (bucket text, path text)
language plpgsql security definer set search_path = public as $$
begin
  -- Every part of a WITH runs to completion. The photo step skips visits the
  -- delete step removes (one statement must not touch a row twice); deleted
  -- visits hand back their photo paths too.
  return query
    with photos as (
      -- RETURNING gives the new (null) value, so take the old path from a subquery.
      update visits v set photo_path = null
        from (select x.id, x.photo_path
                from visits x join societies s on s.id = x.society_id
               where x.photo_path is not null
                 and x.created_at < now() - make_interval(days => s.photo_retention_days)
                 and x.created_at >= now() - make_interval(days => s.visit_retention_days)) expired
       where v.id = expired.id
      returning expired.photo_path as old_path
    ),
    old_visits as (
      delete from visits v using societies s
       where s.id = v.society_id and v.created_at < now() - make_interval(days => s.visit_retention_days)
      returning v.photo_path as old_path
    ),
    old_vehicles as (
      delete from vehicle_logs l using societies s
       where s.id = l.society_id and l.at < now() - make_interval(days => s.visit_retention_days)
    ),
    old_passes as (
      delete from visitor_passes p using societies s
       where s.id = p.society_id and p.valid_until < now() - make_interval(days => s.visit_retention_days)
    ),
    old_ops as (
      delete from gate_ops where processed_at < now() - interval '30 days'
    )
    select 'visitor-photos'::text, x.old_path from (
      select photos.old_path from photos
      union all
      select old_visits.old_path from old_visits where old_visits.old_path is not null
    ) x;
end $$;
revoke execute on function purge_expired_gate_data() from public, anon, authenticated;
grant execute on function purge_expired_gate_data() to service_role;

-- ---------------------------------------------------------------------------
-- NFR-06: visitor requests still unanswered after 30 seconds get an SMS.
-- The jobs Edge Function calls this every minute; each visit is returned once.
-- ---------------------------------------------------------------------------
alter table visits add column fallback_sent_at timestamptz;

create function visits_needing_fallback() returns setof uuid
language sql security definer set search_path = public as $$
  update visits set fallback_sent_at = now()
   where status = 'pending' and fallback_sent_at is null
     and created_at < now() - interval '30 seconds' and created_at > now() - interval '15 minutes'
  returning id;
$$;
revoke execute on function visits_needing_fallback() from public, anon, authenticated;
grant execute on function visits_needing_fallback() to service_role;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function limit_emergency_contacts() from public, anon, authenticated;
revoke execute on function raise_sos(uuid, alert_kind, text) from public, anon, authenticated;
revoke execute on function raise_alarm(uuid, alert_kind, text, uuid) from public, anon, authenticated;
revoke execute on function acknowledge_alert(uuid) from public, anon, authenticated;
revoke execute on function resolve_alert(uuid) from public, anon, authenticated;
revoke execute on function alert_notification_targets(uuid) from public, anon, authenticated;

grant execute on function raise_sos(uuid, alert_kind, text) to authenticated;
grant execute on function raise_alarm(uuid, alert_kind, text, uuid) to authenticated;
grant execute on function acknowledge_alert(uuid) to authenticated;
grant execute on function resolve_alert(uuid) to authenticated;
grant execute on function alert_notification_targets(uuid) to service_role;
