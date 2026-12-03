-- Sprint 7: online payments, offline payments, receipts, allocation.
-- FR-BILL-04, FR-BILL-06, FR-BILL-07, FR-BILL-09 (partial/advance), FR-BILL-10, FR-INT-01.
--
-- Money never passes through us (FR-BILL-10): each society has its own
-- merchant account with a licensed payment aggregator, and residents pay
-- into it. We create the payment request and record the result.

-- ---------------------------------------------------------------------------
-- Settings
-- ---------------------------------------------------------------------------
create table payment_accounts (
  society_id uuid primary key references societies on delete cascade,
  provider text not null default 'razorpay' check (provider in ('razorpay', 'cashfree')),
  merchant_account_id text not null,  -- the society's own account with the aggregator
  status text not null default 'pending' check (status in ('pending', 'active', 'suspended')),
  updated_at timestamptz not null default now()
);
alter table payment_accounts enable row level security;
-- Set up by us during onboarding (service role); the committee can see the status.
create policy managers_read_payment_account on payment_accounts for select using (is_manager(society_id));

-- FR-BILL-07: fees the society passes on to residents, in basis points.
-- UPI is never surcharged (zero-MDR rules); cards and net banking may be.
alter table societies
  add column card_fee_bp int not null default 0 check (card_fee_bp between 0 and 300),
  add column netbanking_fee_bp int not null default 0 check (netbanking_fee_bp between 0 and 300);

alter table payments
  add column fee_paise bigint not null default 0 check (fee_paise >= 0),
  add column fee_passed boolean not null default false, -- true: the resident paid the fee on top
  add column reference text,                            -- cheque number, UTR
  add column failure_reason text;
alter publication supabase_realtime add table payments;

-- Bank and payment charges, for fees the society absorbs.
create or replace function seed_chart_of_accounts(p_society uuid) returns void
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
    (p_society, '5400', 'Repairs and maintenance', 'expense'),
    (p_society, '5500', 'Bank and payment charges', 'expense')
  on conflict (society_id, code) do nothing;
$$;
revoke execute on function seed_chart_of_accounts(uuid) from public, anon, authenticated;
select seed_chart_of_accounts(id) from societies;

-- ---------------------------------------------------------------------------
-- Receipts, posting, allocation
-- ---------------------------------------------------------------------------
create function next_receipt_number(p_society uuid, p_date date) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_fy text := financial_year(p_date);
  v_n int;
begin
  insert into invoice_counters (society_id, fy, last_number) values (p_society, 'RCP ' || v_fy, 1)
  on conflict (society_id, fy) do update set last_number = invoice_counters.last_number + 1
  returning last_number into v_n;
  return 'RCP/' || v_fy || '/' || lpad(v_n::text, 4, '0');
end $$;

-- Applies a flat's unallocated payments to its unpaid bills, oldest first.
-- Runs after every payment and after every bill is issued, so an advance
-- is used up by the next bill.
create function apply_credits(p_unit uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  p record;
  i record;
  v_left bigint;
  v_take bigint;
begin
  for p in
    select pm.id, pm.amount_paise - coalesce((select sum(a.amount_paise) from payment_allocations a where a.payment_id = pm.id), 0) as unallocated
    from payments pm where pm.unit_id = p_unit and pm.status = 'captured'
    order by pm.received_at, pm.created_at
  loop
    v_left := p.unallocated;
    continue when v_left <= 0;
    for i in
      select id, total_paise - paid_paise as due from invoices
      where unit_id = p_unit and status in ('issued', 'partially_paid') and total_paise > paid_paise
      order by due_date, issue_date, number
    loop
      exit when v_left <= 0;
      v_take := least(v_left, i.due);
      insert into payment_allocations (payment_id, invoice_id, amount_paise) values (p.id, i.id, v_take)
      on conflict (payment_id, invoice_id) do update set amount_paise = payment_allocations.amount_paise + excluded.amount_paise;
      update invoices set paid_paise = paid_paise + v_take,
                          status = case when paid_paise + v_take >= total_paise then 'paid' else 'partially_paid' end::invoice_status
       where id = i.id;
      v_left := v_left - v_take;
    end loop;
  end loop;
end $$;

-- Posts a captured payment: money into the bank (or cash in hand), off the
-- flat's dues. A fee the society absorbs goes to bank charges.
create function post_payment(p_payment uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  pm payments;
  v_entry uuid;
  v_absorbed bigint;
  acct record;
begin
  select * into pm from payments where id = p_payment;
  select max(id::text) filter (where code = '1100') as bank, max(id::text) filter (where code = '1150') as cash,
         max(id::text) filter (where code = '1200') as receivable, max(id::text) filter (where code = '5500') as charges
    into acct from accounts where society_id = pm.society_id;
  v_absorbed := case when pm.fee_passed then 0 else pm.fee_paise end;
  insert into journal_entries (society_id, entry_date, memo, source_type, source_id)
  values (pm.society_id, (pm.received_at at time zone 'Asia/Kolkata')::date,
          'Receipt ' || pm.receipt_number || ', flat ' || unit_label(pm.unit_id) || ' (' || pm.method || ')', 'payment', pm.id)
  returning id into v_entry;
  insert into journal_lines (entry_id, account_id, debit_paise)
  values (v_entry, (case when pm.method = 'cash' then acct.cash else acct.bank end)::uuid, pm.amount_paise - v_absorbed);
  if v_absorbed > 0 then
    insert into journal_lines (entry_id, account_id, debit_paise) values (v_entry, acct.charges::uuid, v_absorbed);
  end if;
  insert into journal_lines (entry_id, account_id, unit_id, credit_paise)
  values (v_entry, acct.receivable::uuid, pm.unit_id, pm.amount_paise);
end $$;

create function capture_payment(p_payment uuid) returns payments
language plpgsql security definer set search_path = public as $$
declare
  pm payments;
begin
  update payments set status = 'captured', received_at = coalesce(received_at, now()),
                      receipt_number = next_receipt_number(society_id, coalesce(received_at, now())::date)
   where id = p_payment returning * into pm;
  perform post_payment(pm.id);
  perform apply_credits(pm.unit_id);
  return pm;
end $$;

-- ---------------------------------------------------------------------------
-- Online payment: start (resident), attach the aggregator's id, record the
-- result (webhook, service role).
-- ---------------------------------------------------------------------------
create function start_online_payment(p_unit uuid, p_amount_paise bigint, p_method payment_method)
returns table (payment_id uuid, amount_paise bigint, fee_paise bigint, total_paise bigint, provider text, merchant_account_id text)
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  v_acct payment_accounts;
  v_bp int;
  v_fee bigint;
  v_id uuid;
begin
  select u.society_id into v_society from units u where u.id = p_unit;
  if v_society is null or not coalesce(is_resident_of(p_unit), false) then
    raise exception 'you can only pay for your own flat';
  end if;
  if p_method not in ('upi', 'card', 'netbanking') then
    raise exception 'choose UPI, card or net banking';
  end if;
  if p_amount_paise is null or p_amount_paise < 100 or p_amount_paise > 100000000 then
    raise exception 'amount must be between ₹1 and ₹10,00,000';
  end if;
  select * into v_acct from payment_accounts pa where pa.society_id = v_society and pa.status = 'active';
  if not found then
    raise exception 'online payment is not set up for this society yet';
  end if;
  select case p_method when 'card' then s.card_fee_bp when 'netbanking' then s.netbanking_fee_bp else 0 end
    into v_bp from societies s where s.id = v_society;
  v_fee := round(p_amount_paise * v_bp / 10000.0);
  insert into payments (society_id, unit_id, amount_paise, method, status, gateway, fee_paise, fee_passed)
  values (v_society, p_unit, p_amount_paise, p_method, 'pending', v_acct.provider, v_fee, v_fee > 0)
  returning id into v_id;
  return query select v_id, p_amount_paise, v_fee, p_amount_paise + v_fee, v_acct.provider, v_acct.merchant_account_id;
end $$;

create function attach_gateway_order(p_payment uuid, p_order text) returns void
language sql security definer set search_path = public as $$
  update payments set gateway_order_id = p_order where id = p_payment and status = 'pending' and gateway_order_id is null;
$$;

-- The webhook reports the outcome. Safe to receive twice. The amount the
-- aggregator charged must match what we asked for.
create function record_gateway_payment(
  p_order text, p_gateway_payment text, p_status text, p_charged_paise bigint, p_fee_paise bigint, p_reason text default null
) returns payments
language plpgsql security definer set search_path = public as $$
declare
  pm payments;
  v_expected bigint;
begin
  select * into pm from payments where gateway_order_id = p_order for update;
  if not found then
    raise exception 'no payment for order %', p_order;
  end if;
  if pm.status <> 'pending' then
    return pm; -- already recorded (webhooks are retried)
  end if;
  if p_status = 'failed' then
    update payments set status = 'failed', failure_reason = left(p_reason, 300) where id = pm.id returning * into pm;
    return pm;
  end if;
  if p_status <> 'captured' then
    raise exception 'unknown status %', p_status;
  end if;
  -- (Computed first: a CASE inside an IF condition would end it at its THEN.)
  v_expected := pm.amount_paise + (case when pm.fee_passed then pm.fee_paise else 0 end);
  if p_charged_paise <> v_expected then
    raise exception 'charged % but expected %', p_charged_paise, v_expected;
  end if;
  update payments set gateway_payment_id = p_gateway_payment, received_at = now(),
                      -- The aggregator's actual fee; what the society absorbs is posted to bank charges.
                      fee_paise = case when fee_passed then fee_paise else coalesce(p_fee_paise, 0) end
   where id = pm.id;
  return capture_payment(pm.id);
end $$;

-- ---------------------------------------------------------------------------
-- Offline payments recorded by the office (FR-BILL-06).
-- ---------------------------------------------------------------------------
create function record_offline_payment(
  p_unit uuid, p_amount_paise bigint, p_method payment_method, p_reference text, p_received_on date
) returns payments
language plpgsql security definer set search_path = public as $$
declare
  v_society uuid;
  v_id uuid;
begin
  select society_id into v_society from units where id = p_unit;
  if v_society is null or not coalesce(is_manager(v_society), false) then
    raise exception 'flat not found in your society';
  end if;
  if p_method not in ('cash', 'cheque', 'bank_transfer') then
    raise exception 'record cash, cheque or bank transfer here';
  end if;
  if p_amount_paise is null or p_amount_paise <= 0 then
    raise exception 'amount must be more than 0';
  end if;
  if p_method in ('cheque', 'bank_transfer') and coalesce(trim(p_reference), '') = '' then
    raise exception 'enter the cheque number or transfer reference';
  end if;
  if p_received_on > current_date or p_received_on < current_date - 90 then
    raise exception 'the date must be within the last 90 days';
  end if;
  insert into payments (society_id, unit_id, amount_paise, method, status, reference, recorded_by, received_at)
  values (v_society, p_unit, p_amount_paise, p_method, 'pending', nullif(trim(p_reference), ''), auth.uid(),
          (p_received_on::timestamp + time '12:00') at time zone 'Asia/Kolkata')
  returning id into v_id;
  return capture_payment(v_id);
end $$;

-- Bills issued after an advance use it up straight away.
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
  for v_unit in select distinct unit_id from invoices where run_id = p_run loop
    perform apply_credits(v_unit);
  end loop;
  update invoice_runs set status = 'issued', issued_by = auth.uid(), issued_at = now() where id = p_run returning * into r;
  return r;
end $$;

-- Whether residents can pay online here (they cannot read payment_accounts).
create function online_payment_ready(p_society uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select is_member(p_society) and exists (select 1 from payment_accounts where society_id = p_society and status = 'active');
$$;
revoke execute on function online_payment_ready(uuid) from public, anon, authenticated;
grant execute on function online_payment_ready(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Function access.
-- ---------------------------------------------------------------------------
revoke execute on function seed_chart_of_accounts(uuid) from public, anon, authenticated;
revoke execute on function next_receipt_number(uuid, date) from public, anon, authenticated;
revoke execute on function apply_credits(uuid) from public, anon, authenticated;
revoke execute on function post_payment(uuid) from public, anon, authenticated;
revoke execute on function capture_payment(uuid) from public, anon, authenticated;
revoke execute on function start_online_payment(uuid, bigint, payment_method) from public, anon, authenticated;
revoke execute on function attach_gateway_order(uuid, text) from public, anon, authenticated;
revoke execute on function record_gateway_payment(text, text, text, bigint, bigint, text) from public, anon, authenticated;
revoke execute on function record_offline_payment(uuid, bigint, payment_method, text, date) from public, anon, authenticated;
revoke execute on function issue_invoice_run(uuid) from public, anon, authenticated;

grant execute on function start_online_payment(uuid, bigint, payment_method) to authenticated;
grant execute on function record_offline_payment(uuid, bigint, payment_method, text, date) to authenticated;
grant execute on function issue_invoice_run(uuid) to authenticated;
grant execute on function attach_gateway_order(uuid, text) to service_role;
grant execute on function record_gateway_payment(text, text, text, bigint, bigint, text) to service_role;
