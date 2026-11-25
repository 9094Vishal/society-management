-- Sprint 1: society setup, Excel import, member invites, society switching.
-- FR-SET-01/02/03/04, FR-PLAT-04.

-- ---------------------------------------------------------------------------
-- Member invites. Import creates invites by mobile number; when that person
-- logs in with OTP, claim_invites() turns them into memberships. This way we
-- never create login accounts on someone's behalf.
-- ---------------------------------------------------------------------------
create type invite_status as enum ('pending', 'claimed', 'cancelled');

create table member_invites (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid references units on delete cascade,
  phone text not null check (phone ~ '^\+91[6-9][0-9]{9}$'), -- E.164
  full_name text,
  role member_role not null,
  status invite_status not null default 'pending',
  invited_by uuid default auth.uid() references auth.users,
  claimed_by uuid references auth.users,
  created_at timestamptz not null default now(),
  claimed_at timestamptz
);
-- One live invite per person, flat and role; re-importing the same sheet updates it.
create unique index member_invites_live on member_invites (society_id, unit_id, phone, role) nulls not distinct
  where status = 'pending';

alter table member_invites enable row level security;
create policy manage_invites on member_invites for all
  using (is_manager(society_id)) with check (is_manager(society_id));

create trigger member_invites_audit after insert or update or delete on member_invites
  for each row execute function write_audit();

-- Account codes every society starts with. Billing and opening balances post to these.
create function seed_chart_of_accounts(p_society uuid) returns void
language sql security definer set search_path = public as $$
  insert into accounts (society_id, code, name, type) values
    (p_society, '1100', 'Bank account', 'asset'),
    (p_society, '1150', 'Cash in hand', 'asset'),
    (p_society, '1200', 'Members receivable', 'asset'),
    (p_society, '2100', 'Advances from members', 'liability'),
    (p_society, '3100', 'Sinking fund', 'liability'),
    (p_society, '3200', 'Repair fund', 'liability'),
    (p_society, '3900', 'Opening balances', 'equity'),
    (p_society, '4100', 'Maintenance income', 'income'),
    (p_society, '4200', 'Interest on arrears', 'income'),
    (p_society, '5100', 'Security expenses', 'expense'),
    (p_society, '5200', 'Housekeeping expenses', 'expense'),
    (p_society, '5300', 'Electricity, common areas', 'expense'),
    (p_society, '5400', 'Repairs and maintenance', 'expense')
  on conflict (society_id, code) do nothing;
$$;
revoke execute on function seed_chart_of_accounts(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- create_society: the caller becomes its admin. Societies have no INSERT
-- policy, so this function is the only way in.
-- ---------------------------------------------------------------------------
create function create_society(
  p_name text,
  p_state_code text,
  p_city text,
  p_legal_name text default null,
  p_entity_type society_entity default 'cooperative_society',
  p_registration_number text default null,
  p_address text default null
) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  if auth.uid() is null then
    raise exception 'log in first';
  end if;
  if coalesce(trim(p_name), '') = '' or coalesce(trim(p_city), '') = '' then
    raise exception 'society name and city are required';
  end if;
  -- Pilot guard against abuse: a person can set up at most 5 societies.
  if (select count(*) from memberships where user_id = auth.uid() and role = 'admin') >= 5 then
    raise exception 'you already administer 5 societies; contact support to add more';
  end if;

  insert into societies (name, legal_name, entity_type, registration_number, state_code, city, address)
  values (trim(p_name), nullif(trim(p_legal_name), ''), p_entity_type, nullif(trim(p_registration_number), ''),
          upper(p_state_code), trim(p_city), nullif(trim(p_address), ''))
  returning id into v_id;

  insert into memberships (society_id, user_id, role, status) values (v_id, auth.uid(), 'admin', 'active');
  insert into gates (society_id, name, kind) values (v_id, 'Main gate', 'main');
  perform seed_chart_of_accounts(v_id);
  return v_id;
end $$;
revoke execute on function create_society(text, text, text, text, society_entity, text, text) from public, anon, authenticated;
grant execute on function create_society(text, text, text, text, society_entity, text, text) to authenticated;

-- ---------------------------------------------------------------------------
-- import_units: all-or-nothing import of the Excel template (FR-SET-03).
-- p_rows is a JSON array of objects:
--   { block, number, floor, carpet_area_sqft, unit_type,
--     owner_name, owner_phone, tenant_name, tenant_phone, opening_balance_paise }
-- Phones arrive already normalised to +91XXXXXXXXXX by the app; they are
-- checked again here. Re-importing the same sheet is safe: flats are updated,
-- invites are not duplicated, and an opening balance is posted only once per flat.
-- ---------------------------------------------------------------------------
create function import_units(p_society uuid, p_rows jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  r jsonb;
  v_row int := 0;
  v_block_name text;
  v_block_id uuid;
  v_unit_id uuid;
  v_inserted boolean;
  v_balance bigint;
  v_entry uuid;
  v_receivable uuid;
  v_opening uuid;
  v_phone text;
  v_role member_role;
  v_blocks int := 0;
  v_units_new int := 0;
  v_units_updated int := 0;
  v_invites int := 0;
  v_balances int := 0;
begin
  if not is_manager(p_society) then
    raise exception 'only the committee or manager can import members';
  end if;
  if jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) = 0 then
    raise exception 'nothing to import';
  end if;
  if jsonb_array_length(p_rows) > 5000 then
    raise exception 'import at most 5,000 flats at a time';
  end if;

  select id into v_receivable from accounts where society_id = p_society and code = '1200';
  select id into v_opening from accounts where society_id = p_society and code = '3900';

  for r in select * from jsonb_array_elements(p_rows) loop
    v_row := v_row + 1;
    if coalesce(trim(r ->> 'number'), '') = '' then
      raise exception 'row %: flat number is missing', v_row;
    end if;
    if (r ->> 'carpet_area_sqft') is not null and (r ->> 'carpet_area_sqft')::numeric <= 0 then
      raise exception 'row %: carpet area must be more than 0', v_row;
    end if;

    -- Block: found or created by name.
    v_block_name := nullif(trim(r ->> 'block'), '');
    v_block_id := null;
    if v_block_name is not null then
      select id into v_block_id from blocks where society_id = p_society and name = v_block_name;
      if v_block_id is null then
        insert into blocks (society_id, name) values (p_society, v_block_name) returning id into v_block_id;
        v_blocks := v_blocks + 1;
      end if;
    end if;

    -- Flat: insert, or update the details already there.
    insert into units (society_id, block_id, number, floor, carpet_area_sqft, unit_type)
    values (p_society, v_block_id, trim(r ->> 'number'), (r ->> 'floor')::int,
            (r ->> 'carpet_area_sqft')::numeric, nullif(trim(r ->> 'unit_type'), ''))
    on conflict (society_id, block_id, number) do update set
      floor = coalesce(excluded.floor, units.floor),
      carpet_area_sqft = coalesce(excluded.carpet_area_sqft, units.carpet_area_sqft),
      unit_type = coalesce(excluded.unit_type, units.unit_type)
    returning id, (xmax = 0) into v_unit_id, v_inserted;
    if v_inserted then v_units_new := v_units_new + 1; else v_units_updated := v_units_updated + 1; end if;

    -- Owner and tenant invites.
    foreach v_role in array array['owner', 'tenant']::member_role[] loop
      v_phone := nullif(trim(r ->> (v_role::text || '_phone')), '');
      continue when v_phone is null;
      if v_phone !~ '^\+91[6-9][0-9]{9}$' then
        raise exception 'row %: % mobile % is not a valid Indian mobile number', v_row, v_role, v_phone;
      end if;
      insert into member_invites (society_id, unit_id, phone, full_name, role)
      values (p_society, v_unit_id, v_phone, nullif(trim(r ->> (v_role::text || '_name')), ''), v_role)
      on conflict (society_id, unit_id, phone, role) where status = 'pending'
        do update set full_name = coalesce(excluded.full_name, member_invites.full_name);
      v_invites := v_invites + 1;
    end loop;

    -- Opening balance: positive = the flat owes the society, negative = paid in advance.
    v_balance := coalesce((r ->> 'opening_balance_paise')::bigint, 0);
    if v_balance <> 0 and not exists (
      select 1 from journal_entries where society_id = p_society and source_type = 'opening_balance' and source_id = v_unit_id
    ) then
      if v_receivable is null or v_opening is null then
        raise exception 'accounts 1200 and 3900 are missing; set up the chart of accounts first';
      end if;
      insert into journal_entries (society_id, memo, source_type, source_id)
      values (p_society, 'Opening balance, flat ' || coalesce(v_block_name || '-', '') || trim(r ->> 'number'),
              'opening_balance', v_unit_id)
      returning id into v_entry;
      insert into journal_lines (entry_id, account_id, unit_id, debit_paise, credit_paise) values
        (v_entry, v_receivable, v_unit_id, greatest(v_balance, 0), greatest(-v_balance, 0)),
        (v_entry, v_opening, null, greatest(-v_balance, 0), greatest(v_balance, 0));
      v_balances := v_balances + 1;
    end if;
  end loop;

  return jsonb_build_object(
    'blocks_created', v_blocks,
    'units_created', v_units_new,
    'units_updated', v_units_updated,
    'invites', v_invites,
    'opening_balances_posted', v_balances
  );
end $$;
revoke execute on function import_units(uuid, jsonb) from public, anon, authenticated;
grant execute on function import_units(uuid, jsonb) to authenticated;

-- ---------------------------------------------------------------------------
-- claim_invites: called by the app after every login. Turns pending invites
-- for the caller's verified mobile number into active memberships.
-- ---------------------------------------------------------------------------
create function claim_invites() returns int
language plpgsql security definer set search_path = public as $$
declare
  v_phone text;
  v_count int;
begin
  select phone into v_phone from auth.users where id = auth.uid();
  if v_phone is null or v_phone = '' then
    return 0;
  end if;
  -- Supabase stores auth phones without the leading +.
  if left(v_phone, 1) <> '+' then
    v_phone := '+' || v_phone;
  end if;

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
revoke execute on function claim_invites() from public, anon, authenticated;
grant execute on function claim_invites() to authenticated;

-- ---------------------------------------------------------------------------
-- my_memberships: everything the society switcher needs in one call (FR-PLAT-04).
-- ---------------------------------------------------------------------------
create view my_memberships with (security_invoker = true) as
select m.id, m.society_id, s.name as society_name, s.city, m.unit_id,
       case when u.id is null then null else coalesce(b.name || '-', '') || u.number end as unit_label,
       m.role
from memberships m
join societies s on s.id = m.society_id
left join units u on u.id = m.unit_id
left join blocks b on b.id = u.block_id
where m.user_id = auth.uid() and m.status = 'active';

-- Flats with their people, for the admin console's Members page.
create view unit_roster with (security_invoker = true) as
select u.id, u.society_id, b.name as block, u.number, u.floor, u.carpet_area_sqft, u.unit_type,
       (select string_agg(coalesce(i.full_name, i.phone), ', ' order by i.created_at)
          from member_invites i where i.unit_id = u.id and i.role = 'owner' and i.status <> 'cancelled') as owners,
       (select string_agg(coalesce(i.full_name, i.phone), ', ' order by i.created_at)
          from member_invites i where i.unit_id = u.id and i.role = 'tenant' and i.status <> 'cancelled') as tenants,
       (select count(*) from member_invites i where i.unit_id = u.id and i.status = 'pending') as pending_invites,
       (select count(*) from memberships m where m.unit_id = u.id and m.status = 'active') as active_members
from units u
left join blocks b on b.id = u.block_id;
