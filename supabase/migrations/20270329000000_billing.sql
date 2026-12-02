-- Sprint 6: billing heads, invoice runs, ledger posting.
-- FR-BILL-01, FR-BILL-02, FR-ACC-01 (posting), FR-SET-08 (Maharashtra cap).
--
-- How amounts are worked out (per flat, per month, then times the months in
-- the run, rounded to the rupee per line as societies' bills usually are):
--   fixed          rate_paise
--   per_sqft       rate_paise x carpet area (flats without an area are skipped and reported)
--   non_occupancy  rate_bp / 10000 x the flat's service-charge heads, only for
--                  flats with a tenant. Maharashtra caps this at 10% (1000 bp).

-- ---------------------------------------------------------------------------
-- Billing heads
-- ---------------------------------------------------------------------------
alter table billing_heads drop constraint billing_heads_method_check;
alter table billing_heads add constraint billing_heads_method_check check (method in ('fixed', 'per_sqft', 'non_occupancy'));
alter table billing_heads
  add column rate_bp int check (rate_bp between 0 and 10000),      -- non_occupancy only
  add column service_charge boolean not null default true,         -- counts towards non-occupancy
  add column sort_order int not null default 0;
alter table billing_heads add constraint billing_heads_rate_fits_method check (
  (method = 'non_occupancy') = (rate_bp is not null)
);

alter table accounts add constraint accounts_id_society_key unique (id, society_id);
alter table billing_heads add constraint billing_heads_account_society_fk
  foreign key (income_account_id, society_id) references accounts (id, society_id);
alter table billing_heads add constraint billing_heads_id_society_key unique (id, society_id);

create function check_billing_head() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  -- FR-SET-08: Maharashtra co-operative rules cap non-occupancy charges at
  -- 10% of service charges. (Gujarat: no statutory cap found; legal review pending.)
  if new.method = 'non_occupancy' and new.rate_bp > 1000
     and (select state_code from societies where id = new.society_id) = 'MH' then
    raise exception 'Maharashtra caps non-occupancy charges at 10%% of service charges';
  end if;
  if new.method = 'non_occupancy' then
    new.service_charge := false; -- it is charged on service charges, never part of them
  end if;
  if new.income_account_id is null then
    raise exception 'choose the account this head is credited to';
  end if;
  return new;
end $$;
revoke execute on function check_billing_head() from public, anon, authenticated;
create trigger billing_heads_check before insert or update on billing_heads
  for each row execute function check_billing_head();

-- ---------------------------------------------------------------------------
-- Invoice runs
-- ---------------------------------------------------------------------------
create table invoice_runs (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  period_start date not null check (extract(day from period_start) = 1),
  months int not null check (months in (1, 3, 6, 12)),
  due_date date not null,
  status text not null default 'draft' check (status in ('draft', 'issued', 'cancelled')),
  invoice_count int not null default 0,
  total_paise bigint not null default 0,
  created_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  issued_by uuid references auth.users,
  issued_at timestamptz,
  check (due_date >= period_start)
);
-- One live run per society and period.
create unique index invoice_runs_one_per_period on invoice_runs (society_id, period_start) where status <> 'cancelled';
alter table invoice_runs enable row level security;
create policy managers_read_runs on invoice_runs for select using (is_manager(society_id));
create trigger invoice_runs_audit after insert or update or delete on invoice_runs
  for each row execute function write_audit();

alter table invoices add column run_id uuid references invoice_runs on delete cascade;
-- Drafts carry a temporary number; issued invoices get the next one in the
-- society's series for that financial year (FY runs April to March).
create table invoice_counters (
  society_id uuid not null references societies on delete cascade,
  fy text not null,          -- '2027-28'
  last_number int not null default 0,
  primary key (society_id, fy)
);
alter table invoice_counters enable row level security; -- functions only

create function financial_year(p_date date) returns text language sql immutable as $$
  select case when extract(month from p_date) >= 4
    then extract(year from p_date)::int || '-' || lpad(((extract(year from p_date)::int + 1) % 100)::text, 2, '0')
    else (extract(year from p_date)::int - 1) || '-' || lpad((extract(year from p_date)::int % 100)::text, 2, '0')
  end;
$$;

create function next_invoice_number(p_society uuid, p_date date) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_fy text := financial_year(p_date);
  v_n int;
begin
  insert into invoice_counters (society_id, fy, last_number) values (p_society, v_fy, 1)
  on conflict (society_id, fy) do update set last_number = invoice_counters.last_number + 1
  returning last_number into v_n;
  return 'INV/' || v_fy || '/' || lpad(v_n::text, 4, '0');
end $$;

-- ---------------------------------------------------------------------------
-- What each flat would be billed. Used for the preview and for the run.
-- amount_paise is null (and skipped) when a per-sqft head meets a flat with
-- no carpet area: the preview lists those so the committee can fix them.
-- ---------------------------------------------------------------------------
create function compute_bills(p_society uuid, p_months int)
returns table (unit_id uuid, unit_label text, head_id uuid, head_name text, amount_paise bigint)
language sql stable security definer set search_path = public as $$
  with tenanted as (
    select distinct unit_id from memberships where society_id = p_society and role = 'tenant' and status = 'active'
    union
    select distinct unit_id from member_invites where society_id = p_society and role = 'tenant' and status in ('pending', 'claimed')
  ),
  base as (
    select u.id as unit_id, unit_label(u.id) as unit_label, h.id as head_id, h.name as head_name, h.sort_order, h.method,
           h.service_charge,
           case h.method
             when 'fixed' then h.rate_paise::numeric
             when 'per_sqft' then h.rate_paise * u.carpet_area_sqft
           end as monthly
    from units u
    join billing_heads h on h.society_id = u.society_id and h.active and h.method <> 'non_occupancy'
    where u.society_id = p_society
  ),
  non_occ as (
    select b.unit_id, b.unit_label, h.id, h.name, h.sort_order,
           sum(b.monthly) filter (where b.service_charge) * h.rate_bp / 10000.0 as monthly
    from base b
    join billing_heads h on h.society_id = p_society and h.active and h.method = 'non_occupancy'
    where b.unit_id in (select unit_id from tenanted)
    group by b.unit_id, b.unit_label, h.id, h.name, h.sort_order, h.rate_bp
  )
  select unit_id, unit_label, head_id, head_name, round(monthly * p_months / 100.0)::bigint * 100
  from (
    select unit_id, unit_label, head_id, head_name, sort_order, monthly from base
    union all
    select unit_id, unit_label, id, name, sort_order, monthly from non_occ
  ) all_lines
  where monthly is null or monthly > 0
  order by unit_label, sort_order, head_name;
$$;
revoke execute on function compute_bills(uuid, int) from public, anon, authenticated;

create function preview_invoice_run(p_society uuid, p_months int)
returns table (unit_id uuid, unit_label text, head_id uuid, head_name text, amount_paise bigint)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can bill';
  end if;
  return query select * from compute_bills(p_society, p_months);
end $$;

-- Creates a draft run with draft invoices. Nothing is posted yet.
create function create_invoice_run(p_society uuid, p_period_start date, p_months int, p_due_date date)
returns invoice_runs
language plpgsql security definer set search_path = public as $$
declare
  r invoice_runs;
  v_period_end date := (p_period_start + make_interval(months => p_months) - interval '1 day')::date;
  v_unit uuid;
  v_inv uuid;
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can bill';
  end if;
  if exists (select 1 from invoice_runs where society_id = p_society and status <> 'cancelled'
             and period_start < v_period_end and (period_start + make_interval(months => months))::date > p_period_start) then
    raise exception 'there is already a bill for part of this period';
  end if;
  if not exists (select 1 from compute_bills(p_society, p_months) where amount_paise is not null) then
    raise exception 'nothing to bill: add billing heads and flats first';
  end if;

  insert into invoice_runs (society_id, period_start, months, due_date)
  values (p_society, p_period_start, p_months, p_due_date)
  returning * into r;

  for v_unit in select distinct b.unit_id from compute_bills(p_society, p_months) b where b.amount_paise is not null loop
    insert into invoices (society_id, unit_id, run_id, number, period_start, period_end, issue_date, due_date, status)
    values (p_society, v_unit, r.id, 'DRAFT-' || left(gen_random_uuid()::text, 8), p_period_start, v_period_end,
            least(current_date, p_due_date), p_due_date, 'draft')
    returning id into v_inv;
    insert into invoice_lines (invoice_id, billing_head_id, description, amount_paise)
    select v_inv, b.head_id, b.head_name, b.amount_paise
    from compute_bills(p_society, p_months) b where b.unit_id = v_unit and b.amount_paise is not null;
    update invoices set total_paise = (select sum(amount_paise) from invoice_lines where invoice_id = v_inv) where id = v_inv;
  end loop;

  update invoice_runs set
    invoice_count = (select count(*) from invoices where run_id = r.id),
    total_paise = (select coalesce(sum(total_paise), 0) from invoices where run_id = r.id)
  where id = r.id returning * into r;
  return r;
end $$;

-- Posts one issued invoice: the flat owes the total (members receivable,
-- with the flat), each head's account is credited.
create function post_invoice(p_invoice uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  i invoices;
  v_entry uuid;
  v_receivable uuid;
begin
  select * into i from invoices where id = p_invoice;
  select id into v_receivable from accounts where society_id = i.society_id and code = '1200';
  if v_receivable is null then
    raise exception 'account 1200 (members receivable) is missing';
  end if;
  insert into journal_entries (society_id, entry_date, memo, source_type, source_id)
  values (i.society_id, i.issue_date, 'Invoice ' || i.number || ', flat ' || unit_label(i.unit_id), 'invoice', i.id)
  returning id into v_entry;
  insert into journal_lines (entry_id, account_id, unit_id, debit_paise)
  values (v_entry, v_receivable, i.unit_id, i.total_paise);
  insert into journal_lines (entry_id, account_id, credit_paise)
  select v_entry, coalesce(h.income_account_id, (select id from accounts where society_id = i.society_id and code = '4100')),
         sum(l.amount_paise)
  from invoice_lines l left join billing_heads h on h.id = l.billing_head_id
  where l.invoice_id = i.id
  group by 2;
end $$;
revoke execute on function post_invoice(uuid) from public, anon, authenticated;

create function issue_invoice_run(p_run uuid) returns invoice_runs
language plpgsql security definer set search_path = public as $$
declare
  r invoice_runs;
  v_inv uuid;
begin
  select * into r from invoice_runs where id = p_run for update;
  if not found or not coalesce(is_manager(r.society_id), false) then
    raise exception 'invoice run not found';
  end if;
  if r.status <> 'draft' then
    raise exception 'this run is already %', r.status;
  end if;
  -- Numbers in flat order, so the series reads naturally.
  for v_inv in select i.id from invoices i where i.run_id = p_run order by unit_label(i.unit_id) loop
    -- The invoice is dated the day it is issued, and numbered in that day's financial year.
    update invoices set issue_date = least(current_date, due_date) where id = v_inv;
    update invoices set number = next_invoice_number(r.society_id, issue_date), status = 'issued' where id = v_inv;
    perform post_invoice(v_inv);
  end loop;
  update invoice_runs set status = 'issued', issued_by = auth.uid(), issued_at = now() where id = p_run returning * into r;
  return r;
end $$;

-- Only drafts can be cancelled; an issued bill is corrected with a credit note (later sprint).
create function cancel_invoice_run(p_run uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  r invoice_runs;
begin
  select * into r from invoice_runs where id = p_run for update;
  if not found or not coalesce(is_manager(r.society_id), false) then
    raise exception 'invoice run not found';
  end if;
  if r.status <> 'draft' then
    raise exception 'issued bills cannot be cancelled; use a credit note';
  end if;
  delete from invoices where run_id = p_run;
  update invoice_runs set status = 'cancelled', invoice_count = 0, total_paise = 0 where id = p_run;
end $$;

-- A single charge for one flat (FR-BILL-02), issued and posted at once.
create function create_one_off_invoice(
  p_unit uuid, p_description text, p_amount_paise bigint, p_account_code text, p_due_date date
) returns invoices
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  v_account uuid;
  i invoices;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not coalesce(is_manager(v_society), false) then
    raise exception 'flat not found in your society';
  end if;
  if p_amount_paise is null or p_amount_paise <= 0 then
    raise exception 'amount must be more than 0';
  end if;
  if coalesce(trim(p_description), '') = '' then
    raise exception 'describe the charge';
  end if;
  select id into v_account from accounts where society_id = v_society and code = p_account_code and type in ('income', 'liability');
  if v_account is null then
    raise exception 'choose an income or fund account';
  end if;
  insert into invoices (society_id, unit_id, number, period_start, period_end, issue_date, due_date, total_paise, status)
  values (v_society, p_unit, next_invoice_number(v_society, current_date), current_date, current_date,
          current_date, greatest(p_due_date, current_date), p_amount_paise, 'issued')
  returning * into i;
  insert into invoice_lines (invoice_id, description, amount_paise) values (i.id, trim(p_description), p_amount_paise);
  -- post_invoice credits the head's account; a one-off line has no head, so post directly.
  declare
    v_entry uuid;
  begin
    insert into journal_entries (society_id, memo, source_type, source_id)
    values (v_society, 'Invoice ' || i.number || ', flat ' || unit_label(p_unit) || ': ' || trim(p_description), 'invoice', i.id)
    returning id into v_entry;
    insert into journal_lines (entry_id, account_id, unit_id, debit_paise)
    values (v_entry, (select id from accounts where society_id = v_society and code = '1200'), p_unit, p_amount_paise);
    insert into journal_lines (entry_id, account_id, credit_paise) values (v_entry, v_account, p_amount_paise);
  end;
  return i;
end $$;

-- ---------------------------------------------------------------------------
-- What a flat owes: the members-receivable balance for that flat, from the
-- ledger (opening balance + invoices - payments). Positive = due.
-- ---------------------------------------------------------------------------
create function unit_balance(p_unit uuid) returns bigint
language plpgsql stable security definer set search_path = public as $$
declare
  v_society uuid;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not coalesce(is_resident_of(p_unit) or is_manager(v_society), false) then
    raise exception 'not your flat';
  end if;
  return coalesce((
    select sum(l.debit_paise - l.credit_paise)
    from journal_lines l join accounts a on a.id = l.account_id
    where l.unit_id = p_unit and a.society_id = v_society and a.code = '1200'), 0);
end $$;

-- Dues for every flat, for the committee.
create function society_balances(p_society uuid)
returns table (unit_id uuid, unit_label text, balance_paise bigint)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can see all dues';
  end if;
  return query
    select u.id, unit_label(u.id), coalesce(sum(l.debit_paise - l.credit_paise), 0)::bigint
    from units u
    left join journal_lines l on l.unit_id = u.id
      and l.account_id = (select id from accounts where society_id = p_society and code = '1200')
    where u.society_id = p_society
    group by u.id
    order by 2;
end $$;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function financial_year(date) from public, anon, authenticated;
revoke execute on function next_invoice_number(uuid, date) from public, anon, authenticated;
revoke execute on function preview_invoice_run(uuid, int) from public, anon, authenticated;
revoke execute on function create_invoice_run(uuid, date, int, date) from public, anon, authenticated;
revoke execute on function issue_invoice_run(uuid) from public, anon, authenticated;
revoke execute on function cancel_invoice_run(uuid) from public, anon, authenticated;
revoke execute on function create_one_off_invoice(uuid, text, bigint, text, date) from public, anon, authenticated;
revoke execute on function unit_balance(uuid) from public, anon, authenticated;
revoke execute on function society_balances(uuid) from public, anon, authenticated;

grant execute on function financial_year(date) to authenticated; -- pure date arithmetic
grant execute on function preview_invoice_run(uuid, int) to authenticated;
grant execute on function create_invoice_run(uuid, date, int, date) to authenticated;
grant execute on function issue_invoice_run(uuid) to authenticated;
grant execute on function cancel_invoice_run(uuid) to authenticated;
grant execute on function create_one_off_invoice(uuid, text, bigint, text, date) to authenticated;
grant execute on function unit_balance(uuid) to authenticated;
grant execute on function society_balances(uuid) to authenticated;
