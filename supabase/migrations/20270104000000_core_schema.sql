-- Aangan core schema for the pilot MVP.
-- Rules that hold everywhere:
--   * Every business table carries society_id, and row-level security (RLS)
--     limits every query to societies the caller belongs to (NFR-09).
--   * Money is bigint paise. Never numeric rupees, never float.
--   * Ledger entries are insert-only; mistakes are fixed by reversal (NFR-26).
--   * No Aadhaar numbers anywhere (NFR-15).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------
create type member_role as enum ('owner', 'tenant', 'family', 'guard', 'manager', 'committee', 'admin');
create type membership_status as enum ('invited', 'active', 'removed');
create type society_entity as enum ('cooperative_society', 'apartment_association', 'company', 'other');
create type visit_status as enum ('pending', 'approved', 'denied', 'left_at_gate', 'inside', 'exited', 'expired');
create type visit_kind as enum ('guest', 'delivery', 'cab', 'service', 'daily_help');
create type invoice_status as enum ('draft', 'issued', 'partially_paid', 'paid', 'cancelled');
create type payment_method as enum ('upi', 'card', 'netbanking', 'autopay', 'cash', 'cheque', 'bank_transfer');
create type payment_status as enum ('pending', 'captured', 'failed', 'refunded');
create type account_type as enum ('asset', 'liability', 'equity', 'income', 'expense');
create type ticket_status as enum ('open', 'assigned', 'in_progress', 'resolved', 'closed', 'reopened');

-- ---------------------------------------------------------------------------
-- Societies, structure, people (FR-SET-01/02, FR-RES-01/03, FR-PLAT-02/04)
-- ---------------------------------------------------------------------------
create table societies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  legal_name text,
  entity_type society_entity not null default 'cooperative_society',
  registration_number text,
  state_code text not null check (state_code ~ '^[A-Z]{2}$'), -- 'MH', 'GJ': selects the state rule pack
  city text not null,
  address text,
  gstin text,
  created_at timestamptz not null default now()
);

create table blocks (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  name text not null,
  unique (society_id, name)
);

create table units (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  block_id uuid references blocks on delete restrict,
  number text not null,
  floor int,
  carpet_area_sqft numeric(10, 2) check (carpet_area_sqft > 0),
  unit_type text, -- '2BHK', 'shop', ...
  unique nulls not distinct (society_id, block_id, number)
);

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text,
  phone text,
  preferred_locale text not null default 'en' check (preferred_locale in ('en', 'hi', 'mr', 'gu')),
  created_at timestamptz not null default now()
);

create table memberships (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid references units on delete cascade, -- null for guards and staff
  user_id uuid not null references auth.users on delete cascade,
  role member_role not null,
  status membership_status not null default 'invited',
  directory_visible boolean not null default false, -- FR-RES-03: opt-in, off by default
  created_at timestamptz not null default now(),
  unique nulls not distinct (society_id, unit_id, user_id, role),
  check ((role in ('owner', 'tenant', 'family')) = (unit_id is not null))
);
create index on memberships (user_id) where status = 'active';

create table gates (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  name text not null,
  kind text not null default 'main' -- 'main', 'pedestrian', 'service'
);

-- ---------------------------------------------------------------------------
-- RLS helpers. SECURITY DEFINER so policies on memberships do not recurse.
-- ---------------------------------------------------------------------------
create function has_role(p_society uuid, p_roles member_role[])
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from memberships m
    where m.society_id = p_society and m.user_id = auth.uid()
      and m.status = 'active' and m.role = any (p_roles)
  );
$$;

create function is_member(p_society uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select has_role(p_society, enum_range(null::member_role));
$$;

create function is_manager(p_society uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select has_role(p_society, array['manager', 'committee', 'admin']::member_role[]);
$$;

create function is_guard(p_society uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select has_role(p_society, array['guard']::member_role[]);
$$;

-- Units where the caller lives (owner, tenant or family).
create function is_resident_of(p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from memberships m
    where m.unit_id = p_unit and m.user_id = auth.uid() and m.status = 'active'
      and m.role in ('owner', 'tenant', 'family')
  );
$$;

-- ---------------------------------------------------------------------------
-- Gate (FR-GATE-01..09)
-- ---------------------------------------------------------------------------
create table visitor_passes (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null references units on delete cascade,
  created_by uuid not null default auth.uid() references auth.users,
  kind visit_kind not null default 'guest',
  guest_name text not null,
  guest_phone text,
  code text not null default lpad((floor(random() * 1000000))::int::text, 6, '0'),
  valid_from timestamptz not null default now(),
  valid_until timestamptz not null,
  max_uses int not null default 1 check (max_uses > 0),
  uses int not null default 0,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  check (valid_until > valid_from)
);
create index on visitor_passes (society_id, code) where revoked_at is null;

create table visits (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid references units on delete set null,
  gate_id uuid references gates on delete set null,
  pass_id uuid references visitor_passes on delete set null,
  kind visit_kind not null default 'guest',
  visitor_name text not null,
  visitor_phone text,
  vehicle_number text,                  -- FR-GATE-08
  photo_path text,                      -- storage object; cleared after 90 days
  status visit_status not null default 'pending',
  logged_by uuid default auth.uid() references auth.users,
  decided_by uuid references auth.users,
  decided_at timestamptz,
  entered_at timestamptz,
  exited_at timestamptz,
  client_id uuid unique,                -- set by the guard app so offline retries never duplicate
  created_at timestamptz not null default now()
);
create index on visits (society_id, created_at desc);
create index on visits (unit_id, status);

-- ---------------------------------------------------------------------------
-- Billing (FR-BILL-01..10)
-- ---------------------------------------------------------------------------
create table billing_heads (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  name text not null,                   -- 'Maintenance', 'Sinking fund', ...
  method text not null check (method in ('fixed', 'per_sqft')),
  rate_paise bigint not null check (rate_paise >= 0),
  gst_applicable boolean not null default false,
  income_account_id uuid,               -- set once accounts exist
  active boolean not null default true
);

create table invoices (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null references units on delete restrict,
  number text not null,
  period_start date not null,
  period_end date not null,
  issue_date date not null default current_date,
  due_date date not null,
  total_paise bigint not null default 0 check (total_paise >= 0),
  paid_paise bigint not null default 0 check (paid_paise >= 0),
  status invoice_status not null default 'draft',
  created_at timestamptz not null default now(),
  unique (society_id, number),
  check (period_end >= period_start and due_date >= issue_date)
);
create index on invoices (unit_id, status);

create table invoice_lines (
  id uuid primary key default gen_random_uuid(),
  invoice_id uuid not null references invoices on delete cascade,
  billing_head_id uuid references billing_heads,
  description text not null,
  amount_paise bigint not null,
  gst_paise bigint not null default 0
);

create table payments (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null references units on delete restrict,
  amount_paise bigint not null check (amount_paise > 0),
  method payment_method not null,
  status payment_status not null default 'pending',
  gateway text,                          -- payment aggregator name; null for offline
  gateway_order_id text,
  gateway_payment_id text unique,        -- webhook idempotency
  receipt_number text,
  received_at timestamptz,
  recorded_by uuid references auth.users, -- manager, for cash and cheque
  created_at timestamptz not null default now(),
  unique (society_id, receipt_number)
);

create table payment_allocations (
  payment_id uuid not null references payments on delete restrict,
  invoice_id uuid not null references invoices on delete restrict,
  amount_paise bigint not null check (amount_paise > 0),
  primary key (payment_id, invoice_id)
);

-- ---------------------------------------------------------------------------
-- Double-entry ledger (FR-ACC-01, NFR-26). Built now so invoices and receipts
-- post real entries from day one, even before the accounting screens exist.
-- ---------------------------------------------------------------------------
create table accounts (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  code text not null,
  name text not null,
  type account_type not null,
  unique (society_id, code)
);
alter table billing_heads add foreign key (income_account_id) references accounts;

create table journal_entries (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  entry_date date not null default current_date,
  memo text not null,
  source_type text,                      -- 'invoice', 'payment', 'manual'
  source_id uuid,
  reverses_id uuid references journal_entries,
  created_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now()
);

create table journal_lines (
  id uuid primary key default gen_random_uuid(),
  entry_id uuid not null references journal_entries on delete restrict,
  account_id uuid not null references accounts on delete restrict,
  unit_id uuid references units,         -- member sub-ledger
  debit_paise bigint not null default 0 check (debit_paise >= 0),
  credit_paise bigint not null default 0 check (credit_paise >= 0),
  check ((debit_paise = 0) <> (credit_paise = 0))
);
create index on journal_lines (account_id);
create index on journal_lines (unit_id) where unit_id is not null;

create function forbid_change() returns trigger language plpgsql as $$
begin
  raise exception '% rows cannot be changed or deleted; post a reversal instead', tg_table_name;
end $$;

create trigger journal_entries_immutable before update or delete on journal_entries
  for each row execute function forbid_change();
create trigger journal_lines_immutable before update or delete on journal_lines
  for each row execute function forbid_change();

-- Every entry must balance. Checked at commit so lines can be inserted one by one.
create function check_entry_balanced() returns trigger language plpgsql as $$
declare
  v_debit bigint;
  v_credit bigint;
  v_lines int;
begin
  select coalesce(sum(debit_paise), 0), coalesce(sum(credit_paise), 0), count(*)
    into v_debit, v_credit, v_lines
    from journal_lines where entry_id = new.entry_id;
  if v_lines < 2 or v_debit <> v_credit then
    raise exception 'journal entry % is unbalanced (debit %, credit %, % lines)',
      new.entry_id, v_debit, v_credit, v_lines;
  end if;
  return null;
end $$;

create constraint trigger journal_lines_balanced after insert on journal_lines
  deferrable initially deferred for each row execute function check_entry_balanced();

-- ---------------------------------------------------------------------------
-- Communication and helpdesk (FR-COM-01/04, FR-HELP-01..03)
-- ---------------------------------------------------------------------------
create table notices (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  title text not null,
  body text not null,
  is_emergency boolean not null default false,
  pinned boolean not null default false,
  created_by uuid default auth.uid() references auth.users,
  published_at timestamptz not null default now()
);

create table notice_reads (
  notice_id uuid not null references notices on delete cascade,
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  read_at timestamptz not null default now(),
  primary key (notice_id, user_id)
);

create table tickets (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid references units on delete set null, -- null for common areas
  raised_by uuid not null default auth.uid() references auth.users,
  category text not null,
  description text not null,
  location text,
  status ticket_status not null default 'open',
  assigned_to uuid references auth.users,
  sla_due_at timestamptz,
  rating int check (rating between 1 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on tickets (society_id, status);

create table ticket_comments (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references tickets on delete cascade,
  author_id uuid not null default auth.uid() references auth.users,
  body text not null,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Tamper-evident audit log (FR-PLAT-08). Each row hashes the previous row,
-- so an edit or deletion anywhere breaks the chain.
-- ---------------------------------------------------------------------------
create table audit_log (
  id bigint generated always as identity primary key,
  society_id uuid,
  actor_id uuid,
  action text not null,                  -- INSERT / UPDATE / DELETE
  table_name text not null,
  record_id uuid,
  old_row jsonb,
  new_row jsonb,
  at timestamptz not null default now(),
  prev_hash text,
  hash text not null
);
create index on audit_log (society_id, at desc);

create trigger audit_log_immutable before update or delete on audit_log
  for each row execute function forbid_change();

create function write_audit() returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_old jsonb := case when tg_op <> 'INSERT' then to_jsonb(old) end;
  v_new jsonb := case when tg_op <> 'DELETE' then to_jsonb(new) end;
  v_row jsonb := coalesce(v_new, v_old);
  v_prev text;
  v_at timestamptz := clock_timestamp();
begin
  perform pg_advisory_xact_lock(hashtext('audit_log_chain'));
  select hash into v_prev from audit_log order by id desc limit 1;
  insert into audit_log (society_id, actor_id, action, table_name, record_id, old_row, new_row, at, prev_hash, hash)
  values (
    (v_row ->> 'society_id')::uuid, auth.uid(), tg_op, tg_table_name, (v_row ->> 'id')::uuid,
    v_old, v_new, v_at, v_prev,
    encode(digest(concat_ws('|', v_prev, tg_op, tg_table_name, v_old::text, v_new::text, v_at::text), 'sha256'), 'hex')
  );
  return null;
end $$;

do $$
declare t text;
begin
  foreach t in array array['memberships', 'billing_heads', 'invoices', 'payments', 'payment_allocations', 'accounts', 'journal_entries']
  loop
    execute format('create trigger %I_audit after insert or update or delete on %I for each row execute function write_audit()', t, t);
  end loop;
end $$;

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------
alter table societies enable row level security;
alter table blocks enable row level security;
alter table units enable row level security;
alter table profiles enable row level security;
alter table memberships enable row level security;
alter table gates enable row level security;
alter table visitor_passes enable row level security;
alter table visits enable row level security;
alter table billing_heads enable row level security;
alter table invoices enable row level security;
alter table invoice_lines enable row level security;
alter table payments enable row level security;
alter table payment_allocations enable row level security;
alter table accounts enable row level security;
alter table journal_entries enable row level security;
alter table journal_lines enable row level security;
alter table notices enable row level security;
alter table notice_reads enable row level security;
alter table tickets enable row level security;
alter table ticket_comments enable row level security;
alter table audit_log enable row level security;

-- Structure: members read, managers write.
create policy read_society on societies for select using (is_member(id));
create policy manage_society on societies for update using (is_manager(id));

create policy read_blocks on blocks for select using (is_member(society_id));
create policy manage_blocks on blocks for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy read_units on units for select using (is_member(society_id));
create policy manage_units on units for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy read_gates on gates for select using (is_member(society_id));
create policy manage_gates on gates for all using (is_manager(society_id)) with check (is_manager(society_id));

-- Profiles: your own; managers see members of their societies.
create policy own_profile on profiles for all using (id = auth.uid()) with check (id = auth.uid());
create policy managers_read_profiles on profiles for select using (
  exists (select 1 from memberships m where m.user_id = profiles.id and is_manager(m.society_id))
);

-- Memberships: your own rows, and managers manage all in their society.
-- The resident directory (FR-RES-03) will be a view that honours directory_visible.
create policy own_memberships on memberships for select using (user_id = auth.uid());
create policy manage_memberships on memberships for all using (is_manager(society_id)) with check (is_manager(society_id));

-- Pre-approvals: residents manage their unit's passes; guards read them to validate.
create policy resident_passes on visitor_passes for all
  using (is_resident_of(unit_id)) with check (is_resident_of(unit_id) and created_by = auth.uid());
create policy guard_reads_passes on visitor_passes for select using (is_guard(society_id) or is_manager(society_id));

-- Visits: guards log and update at their society; residents see and decide for their unit.
create policy guard_visits on visits for all using (is_guard(society_id)) with check (is_guard(society_id));
create policy resident_reads_visits on visits for select using (is_resident_of(unit_id));
create policy manager_reads_visits on visits for select using (is_manager(society_id));

-- Residents decide through this function rather than a direct UPDATE, so they
-- can change only the decision, never the visitor's details.
create function decide_visit(p_visit uuid, p_decision visit_status)
returns visits language plpgsql security definer set search_path = public as $$
declare
  v visits;
begin
  if p_decision not in ('approved', 'denied', 'left_at_gate') then
    raise exception 'invalid decision %', p_decision;
  end if;
  update visits
     set status = p_decision, decided_by = auth.uid(), decided_at = now()
   where id = p_visit and status = 'pending' and is_resident_of(unit_id)
  returning * into v;
  if not found then
    raise exception 'visit not found, already decided, or not for your unit';
  end if;
  return v;
end $$;
revoke execute on function decide_visit(uuid, visit_status) from public, anon, authenticated;
grant execute on function decide_visit(uuid, visit_status) to authenticated;

-- Billing: residents read their unit's bills and payments; managers manage.
-- Online payments are written by the payment webhook with the service role.
create policy read_heads on billing_heads for select using (is_member(society_id));
create policy manage_heads on billing_heads for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy resident_invoices on invoices for select using (is_resident_of(unit_id) and status <> 'draft');
create policy manage_invoices on invoices for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy read_invoice_lines on invoice_lines for select using (
  exists (select 1 from invoices i where i.id = invoice_id
          and (is_manager(i.society_id) or (is_resident_of(i.unit_id) and i.status <> 'draft')))
);
create policy manage_invoice_lines on invoice_lines for all using (
  exists (select 1 from invoices i where i.id = invoice_id and is_manager(i.society_id))
) with check (
  exists (select 1 from invoices i where i.id = invoice_id and is_manager(i.society_id))
);
create policy resident_payments on payments for select using (is_resident_of(unit_id));
create policy manage_payments on payments for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy read_allocations on payment_allocations for select using (
  exists (select 1 from payments p where p.id = payment_id and (is_manager(p.society_id) or is_resident_of(p.unit_id)))
);
create policy manage_allocations on payment_allocations for insert with check (
  exists (select 1 from payments p where p.id = payment_id and is_manager(p.society_id))
);

-- Ledger: managers read and post (insert only; triggers block edits).
create policy manage_accounts on accounts for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy read_entries on journal_entries for select using (is_manager(society_id));
create policy post_entries on journal_entries for insert with check (is_manager(society_id));
create policy read_lines on journal_lines for select using (
  exists (select 1 from journal_entries e where e.id = entry_id and is_manager(e.society_id))
);
create policy post_lines on journal_lines for insert with check (
  exists (select 1 from journal_entries e join accounts a on a.id = account_id
          where e.id = entry_id and is_manager(e.society_id) and a.society_id = e.society_id)
);

-- Notices.
create policy read_notices on notices for select using (is_member(society_id));
create policy manage_notices on notices for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy own_reads on notice_reads for all using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Helpdesk: you see what you raised or what is about your unit; managers see all.
create policy resident_tickets on tickets for select using (raised_by = auth.uid() or is_resident_of(unit_id));
create policy resident_raises on tickets for insert with check (
  raised_by = auth.uid() and is_member(society_id) and (unit_id is null or is_resident_of(unit_id))
);
create policy manage_tickets on tickets for all using (is_manager(society_id)) with check (is_manager(society_id));
create policy ticket_comments_rw on ticket_comments for all using (
  exists (select 1 from tickets t where t.id = ticket_id
          and (t.raised_by = auth.uid() or is_resident_of(t.unit_id) or is_manager(t.society_id)))
) with check (
  author_id = auth.uid() and exists (select 1 from tickets t where t.id = ticket_id
          and (t.raised_by = auth.uid() or is_resident_of(t.unit_id) or is_manager(t.society_id)))
);

-- Audit log: committee and admins only.
create policy read_audit on audit_log for select using (
  has_role(society_id, array['committee', 'admin']::member_role[])
);

-- ---------------------------------------------------------------------------
-- Retention (FR-GATE-09): visit records 12 months, photos 90 days.
-- Scheduled daily with pg_cron in the hosted project (see supabase/README.md).
-- ---------------------------------------------------------------------------
create function purge_expired_gate_data() returns void language sql security definer set search_path = public as $$
  update visits set photo_path = null
    where photo_path is not null and created_at < now() - interval '90 days';
  delete from visits where created_at < now() - interval '12 months';
  delete from visitor_passes where valid_until < now() - interval '12 months';
$$;
revoke execute on function purge_expired_gate_data() from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Realtime: residents get approval requests the moment the guard logs them
-- (NFR-01: under 5 s at p95). RLS still decides who receives each change.
-- ---------------------------------------------------------------------------
alter publication supabase_realtime add table visits;
