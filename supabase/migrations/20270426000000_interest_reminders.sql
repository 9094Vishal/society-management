-- Sprint 8: interest and late fees, reminders, defaulters, collection.
-- FR-BILL-03, FR-BILL-08, FR-SET-08 (Maharashtra cap), FR-PLAT-05 (quiet hours).
--
-- Interest: simple, at the society's yearly rate, on the unpaid part of each
-- bill's charges (never on interest or late fees), from the due date plus the
-- grace period, charged on the next bill. A flat late fee is charged once per
-- overdue bill. Payments count against charges first. Opening balances from
-- the import carry no interest. Maharashtra caps the rate at 12% a year.

-- ---------------------------------------------------------------------------
-- Settings
-- ---------------------------------------------------------------------------
alter table societies
  add column interest_rate_bp int not null default 0 check (interest_rate_bp between 0 and 2400),
  add column interest_grace_days int not null default 0 check (interest_grace_days between 0 and 90),
  add column late_fee_paise bigint not null default 0 check (late_fee_paise between 0 and 1000000),
  -- Days relative to the due date: negative before, positive after.
  add column reminder_offsets int[] not null default '{-3,1,7}';

create function check_society_rules() returns trigger language plpgsql as $$
begin
  if new.state_code = 'MH' and new.interest_rate_bp > 1200 then
    raise exception 'Maharashtra caps interest on arrears at 12%% a year (simple)';
  end if;
  -- Gujarat: no statutory cap found; 18% ceiling until legal review (BRD open decision).
  if new.state_code <> 'MH' and new.interest_rate_bp > 1800 then
    raise exception 'interest above 18%% a year is not allowed';
  end if;
  if cardinality(new.reminder_offsets) > 6 or exists (select 1 from unnest(new.reminder_offsets) o where o not between -30 and 60) then
    raise exception 'reminders: at most 6, between 30 days before and 60 days after the due date';
  end if;
  return new;
end $$;
revoke execute on function check_society_rules() from public, anon, authenticated;
create trigger societies_rules before insert or update on societies
  for each row execute function check_society_rules();

-- ---------------------------------------------------------------------------
-- Invoice lines know what they are; arrears lines point at the bill they charge for.
-- ---------------------------------------------------------------------------
alter table invoice_lines
  add column kind text not null default 'charge' check (kind in ('charge', 'interest', 'late_fee')),
  add column for_invoice_id uuid references invoices on delete set null,
  add column interest_from date,
  add column interest_to date;

alter table invoices
  add column interest_charged_to date,          -- interest up to this date is already billed
  add column late_fee_charged boolean not null default false;

-- What each overdue bill owes in interest and late fee as of a date.
create function compute_arrears(p_society uuid, p_as_of date)
returns table (unit_id uuid, unit_label text, for_invoice_id uuid, invoice_number text, kind text,
               amount_paise bigint, interest_from date, interest_to date)
language sql stable security definer set search_path = public as $$
  with s as (select * from societies where id = p_society),
  overdue as (
    select i.*, greatest(0,
             (select coalesce(sum(l.amount_paise), 0) from invoice_lines l where l.invoice_id = i.id and l.kind = 'charge')
             - i.paid_paise) as base,
           greatest(i.due_date + (select interest_grace_days from s), coalesce(i.interest_charged_to, '-infinity'::date)) as accrue_from
    from invoices i
    where i.society_id = p_society and i.status in ('issued', 'partially_paid')
      and i.due_date + (select interest_grace_days from s) < p_as_of
  )
  select o.unit_id, unit_label(o.unit_id), o.id, o.number, 'interest',
         (round(o.base * (select interest_rate_bp from s) / 10000.0 * (p_as_of - o.accrue_from) / 365.0 / 100.0) * 100)::bigint,
         o.accrue_from, p_as_of
  from overdue o
  where (select interest_rate_bp from s) > 0 and o.base > 0 and p_as_of > o.accrue_from
  union all
  select o.unit_id, unit_label(o.unit_id), o.id, o.number, 'late_fee', (select late_fee_paise from s), null, null
  from overdue o
  where (select late_fee_paise from s) > 0 and not o.late_fee_charged and o.base > 0;
$$;
revoke execute on function compute_arrears(uuid, date) from public, anon, authenticated;

-- Preview now takes the period start (interest runs up to it) and adds one
-- interest line and one late-fee line per flat.
drop function preview_invoice_run(uuid, int);
create function preview_invoice_run(p_society uuid, p_months int, p_period_start date)
returns table (unit_id uuid, unit_label text, head_id uuid, head_name text, amount_paise bigint)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can bill';
  end if;
  return query
    select * from compute_bills(p_society, p_months)
    union all
    select a.unit_id, a.unit_label, null::uuid,
           case a.kind when 'interest' then 'Interest on arrears' else 'Late payment charge' end,
           sum(a.amount_paise)::bigint
    from compute_arrears(p_society, p_period_start) a
    where a.amount_paise > 0
    group by a.unit_id, a.unit_label, a.kind
    order by 2, 4;
end $$;
revoke execute on function preview_invoice_run(uuid, int, date) from public, anon, authenticated;
grant execute on function preview_invoice_run(uuid, int, date) to authenticated;

create or replace function create_invoice_run(p_society uuid, p_period_start date, p_months int, p_due_date date)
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
  -- One draft at a time, so the same arrears are never put on two bills.
  if exists (select 1 from invoice_runs where society_id = p_society and status = 'draft' and id <> r.id) then
    raise exception 'issue or cancel the other draft bill first';
  end if;

  for v_unit in
    select b.unit_id from compute_bills(p_society, p_months) b where b.amount_paise is not null
    union
    select a.unit_id from compute_arrears(p_society, p_period_start) a where a.amount_paise > 0
  loop
    insert into invoices (society_id, unit_id, run_id, number, period_start, period_end, issue_date, due_date, status)
    values (p_society, v_unit, r.id, 'DRAFT-' || left(gen_random_uuid()::text, 8), p_period_start, v_period_end,
            least(current_date, p_due_date), p_due_date, 'draft')
    returning id into v_inv;
    insert into invoice_lines (invoice_id, billing_head_id, description, amount_paise, kind)
    select v_inv, b.head_id, b.head_name, b.amount_paise, 'charge'
    from compute_bills(p_society, p_months) b where b.unit_id = v_unit and b.amount_paise is not null;
    insert into invoice_lines (invoice_id, description, amount_paise, kind, for_invoice_id, interest_from, interest_to)
    select v_inv,
           case a.kind
             when 'interest' then 'Interest on arrears, ' || a.invoice_number || ' (' || (a.interest_to - a.interest_from) || ' days)'
             else 'Late payment charge, ' || a.invoice_number
           end,
           a.amount_paise, a.kind, a.for_invoice_id, a.interest_from, a.interest_to
    from compute_arrears(p_society, p_period_start) a where a.unit_id = v_unit and a.amount_paise > 0;
    update invoices set total_paise = (select sum(amount_paise) from invoice_lines where invoice_id = v_inv) where id = v_inv;
  end loop;

  update invoice_runs set
    invoice_count = (select count(*) from invoices where run_id = r.id),
    total_paise = (select coalesce(sum(total_paise), 0) from invoices where run_id = r.id)
  where id = r.id returning * into r;
  return r;
end $$;

-- Interest and late fees are credited to 4200 (interest on arrears).
create or replace function post_invoice(p_invoice uuid) returns void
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
  select v_entry,
         coalesce(h.income_account_id,
                  (select id from accounts where society_id = i.society_id
                     and code = case when l.kind in ('interest', 'late_fee') then '4200' else '4100' end)),
         sum(l.amount_paise)
  from invoice_lines l left join billing_heads h on h.id = l.billing_head_id
  where l.invoice_id = i.id
  group by 2;
end $$;

-- Issuing also records which arrears are now billed.
create or replace function issue_invoice_run(p_run uuid) returns invoice_runs
language plpgsql security definer set search_path = public as $$
declare
  r invoice_runs;
  v_inv uuid;
  v_unit uuid;
begin
  select * into r from invoice_runs where id = p_run for update;
  if not found or not coalesce(is_manager(r.society_id), false) then
    raise exception 'invoice run not found';
  end if;
  if r.status <> 'draft' then
    raise exception 'this run is already %', r.status;
  end if;
  for v_inv in select i.id from invoices i where i.run_id = p_run order by unit_label(i.unit_id) loop
    update invoices set issue_date = least(current_date, due_date) where id = v_inv;
    update invoices set number = next_invoice_number(r.society_id, issue_date), status = 'issued' where id = v_inv;
    perform post_invoice(v_inv);
  end loop;
  update invoices o set interest_charged_to = greatest(coalesce(o.interest_charged_to, l.interest_to), l.interest_to)
    from invoice_lines l join invoices i on i.id = l.invoice_id
   where i.run_id = p_run and l.kind = 'interest' and l.for_invoice_id = o.id;
  update invoices o set late_fee_charged = true
    from invoice_lines l join invoices i on i.id = l.invoice_id
   where i.run_id = p_run and l.kind = 'late_fee' and l.for_invoice_id = o.id;
  for v_unit in select distinct unit_id from invoices where run_id = p_run loop
    perform apply_credits(v_unit);
  end loop;
  update invoice_runs set status = 'issued', issued_by = auth.uid(), issued_at = now() where id = p_run returning * into r;
  return r;
end $$;

-- ---------------------------------------------------------------------------
-- Defaulters and collection (FR-BILL-08)
-- ---------------------------------------------------------------------------
create table reminders (
  id uuid primary key default gen_random_uuid(),
  society_id uuid not null references societies on delete cascade,
  unit_id uuid not null,
  invoice_id uuid references invoices on delete cascade,
  reason text not null check (reason in ('upcoming', 'overdue', 'manual')),
  offset_days int,
  created_by uuid default auth.uid() references auth.users,
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  foreign key (unit_id, society_id) references units (id, society_id) on delete cascade
);
-- Each scheduled reminder once per bill and offset.
create unique index reminders_once on reminders (invoice_id, offset_days) where reason <> 'manual';
alter table reminders enable row level security;
create policy managers_read_reminders on reminders for select using (is_manager(society_id));

create function society_defaulters(p_society uuid, p_as_of date default current_date)
returns table (unit_id uuid, unit_label text, overdue_paise bigint, oldest_due date, days_overdue int,
               overdue_bills int, last_reminded timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can see defaulters';
  end if;
  return query
    select i.unit_id, unit_label(i.unit_id), sum(i.total_paise - i.paid_paise)::bigint, min(i.due_date),
           (p_as_of - min(i.due_date))::int, count(*)::int,
           (select max(r.created_at) from reminders r where r.unit_id = i.unit_id)
    from invoices i
    where i.society_id = p_society and i.status in ('issued', 'partially_paid') and i.due_date < p_as_of
    group by i.unit_id
    order by 5 desc, 3 desc;
end $$;

create function society_collection(p_society uuid)
returns table (run_id uuid, period_start date, months int, billed_paise bigint, collected_paise bigint)
language plpgsql stable security definer set search_path = public as $$
begin
  if not coalesce(is_manager(p_society), false) then
    raise exception 'only the committee or manager can see collection';
  end if;
  return query
    select r.id, r.period_start, r.months, coalesce(sum(i.total_paise), 0)::bigint, coalesce(sum(i.paid_paise), 0)::bigint
    from invoice_runs r left join invoices i on i.run_id = r.id
    where r.society_id = p_society and r.status = 'issued'
    group by r.id
    order by r.period_start desc
    limit 12;
end $$;

-- ---------------------------------------------------------------------------
-- Reminders: the jobs function calls queue_due_reminders and take_reminders
-- every 15 minutes. The committee can also remind a flat by hand.
-- ---------------------------------------------------------------------------
create function queue_due_reminders(p_today date default (now() at time zone 'Asia/Kolkata')::date) returns int
language plpgsql security definer set search_path = public as $$
declare
  v_count int;
begin
  insert into reminders (society_id, unit_id, invoice_id, reason, offset_days, created_by)
  select i.society_id, i.unit_id, i.id, case when o < 0 then 'upcoming' else 'overdue' end, o, null
  from invoices i
  join societies s on s.id = i.society_id
  cross join lateral unnest(s.reminder_offsets) o
  where i.status in ('issued', 'partially_paid') and i.due_date + o = p_today
  on conflict do nothing;
  get diagnostics v_count = row_count;
  return v_count;
end $$;

create function queue_manual_reminder(p_unit uuid) returns reminders
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  r reminders;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not coalesce(is_manager(v_society), false) then
    raise exception 'flat not found in your society';
  end if;
  if exists (select 1 from reminders where unit_id = p_unit and created_at > now() - interval '24 hours') then
    raise exception 'this flat was reminded in the last 24 hours';
  end if;
  if not exists (select 1 from invoices where unit_id = p_unit and status in ('issued', 'partially_paid')) then
    raise exception 'this flat has no unpaid bills';
  end if;
  insert into reminders (society_id, unit_id, reason) values (v_society, p_unit, 'manual') returning * into r;
  return r;
end $$;

-- Reminders to send now, with who to tell, marked sent. Nothing outside
-- 09:00–20:00 India time (quiet hours, FR-PLAT-05); they wait for the morning.
create function take_reminders(p_now timestamptz default now())
returns table (reminder_id uuid, reason text, society_name text, unit_label text, due_paise bigint, due_date date,
               phones text[], tokens text[])
language plpgsql security definer set search_path = public as $$
declare
  v_hour int := extract(hour from p_now at time zone 'Asia/Kolkata');
begin
  if v_hour < 9 or v_hour >= 20 then
    return;
  end if;
  return query
    with picked as (
      update reminders r set sent_at = p_now
       where r.sent_at is null and r.created_at > p_now - interval '3 days'
         -- still unpaid
         and exists (select 1 from invoices i where i.unit_id = r.unit_id and i.status in ('issued', 'partially_paid')
                     and (r.invoice_id is null or i.id = r.invoice_id))
      returning r.id, r.reason, r.society_id, r.unit_id, r.invoice_id
    )
    select p.id, p.reason, s.name, unit_label(p.unit_id),
           (select sum(i.total_paise - i.paid_paise)::bigint from invoices i
             where i.unit_id = p.unit_id and i.status in ('issued', 'partially_paid')),
           (select min(i.due_date) from invoices i
             where i.unit_id = p.unit_id and i.status in ('issued', 'partially_paid')),
           (select array_agg(distinct coalesce(pr.phone, '+' || ltrim(au.phone, '+')))
              from memberships m join auth.users au on au.id = m.user_id left join profiles pr on pr.id = m.user_id
             where m.unit_id = p.unit_id and m.status = 'active' and m.role in ('owner', 'tenant')),
           (select coalesce(array_agg(t.token), '{}')
              from memberships m join push_tokens t on t.user_id = m.user_id
             where m.unit_id = p.unit_id and m.status = 'active' and m.role in ('owner', 'tenant'))
    from picked p join societies s on s.id = p.society_id;
end $$;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function society_defaulters(uuid, date) from public, anon, authenticated;
revoke execute on function society_collection(uuid) from public, anon, authenticated;
revoke execute on function queue_due_reminders(date) from public, anon, authenticated;
revoke execute on function queue_manual_reminder(uuid) from public, anon, authenticated;
revoke execute on function take_reminders(timestamptz) from public, anon, authenticated;
revoke execute on function create_invoice_run(uuid, date, int, date) from public, anon, authenticated;
revoke execute on function issue_invoice_run(uuid) from public, anon, authenticated;
revoke execute on function post_invoice(uuid) from public, anon, authenticated;

grant execute on function society_defaulters(uuid, date) to authenticated;
grant execute on function society_collection(uuid) to authenticated;
grant execute on function queue_manual_reminder(uuid) to authenticated;
grant execute on function create_invoice_run(uuid, date, int, date) to authenticated;
grant execute on function issue_invoice_run(uuid) to authenticated;
grant execute on function queue_due_reminders(date) to service_role;
grant execute on function take_reminders(timestamptz) to service_role;
