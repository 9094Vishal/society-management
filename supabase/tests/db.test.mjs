// Database tests: run every migration on a throwaway Postgres and check the
// security and accounting rules. No Docker needed.
//   cd supabase/tests && npm install && npm test
import EmbeddedPostgres from 'embedded-postgres';
import pg from 'pg';
import { readdirSync, readFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';

const here = dirname(fileURLToPath(import.meta.url));
const migrationsDir = join(here, '..', 'migrations');
const dataDir = mkdtempSync(join(tmpdir(), 'aangan-pg-'));
const port = 54400 + Math.floor(Math.random() * 500);
const server = new EmbeddedPostgres({ databaseDir: dataDir, user: 'postgres', password: 'postgres', port, persistent: false,
  initdbFlags: ['--encoding=UTF8', '--locale=C'], onLog: () => {}, onError: () => {},
});
let db;

// Minimal stand-ins for what Supabase provides: the auth schema, auth.uid(),
// and the anon / authenticated / service_role roles.
const supabaseShim = `
  create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
  create publication supabase_realtime;
  create schema auth;
  create table auth.users (id uuid primary key, phone text);
  create function auth.uid() returns uuid language sql stable as
    $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
  grant usage on schema auth to anon, authenticated, service_role;
  grant execute on function auth.uid() to anon, authenticated, service_role;
  -- Supabase Storage, reduced to what the policies use.
  create schema storage;
  create table storage.buckets (id text primary key, name text, public boolean, file_size_limit bigint, allowed_mime_types text[]);
  create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text references storage.buckets,
                                name text not null, owner uuid default auth.uid());
  alter table storage.objects enable row level security;
  create function storage.foldername(name text) returns text[] language sql immutable as
    $$ select (string_to_array(name, '/'))[1:array_length(string_to_array(name, '/'), 1) - 1] $$;
  grant usage on schema storage to anon, authenticated, service_role;
  grant all on storage.objects to authenticated, service_role;
  -- Supabase grants every new function to these roles; mirror it so tests catch functions left open.
  alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
`;

const ids = {
  s1: '10000000-0000-0000-0000-000000000001', s2: '10000000-0000-0000-0000-000000000002',
  u101: '20000000-0000-0000-0000-000000000101', u102: '20000000-0000-0000-0000-000000000102',
  u201: '20000000-0000-0000-0000-000000000201',
  asha: '30000000-0000-0000-0000-00000000000a', // owner of 101, society 1
  ravi: '30000000-0000-0000-0000-00000000000b', // owner of 102, society 1
  guard: '30000000-0000-0000-0000-00000000000c', // guard, society 1
  mgr: '30000000-0000-0000-0000-00000000000d', // committee, society 1
  zoya: '30000000-0000-0000-0000-00000000000e', // owner of 201, society 2
  gate: '40000000-0000-0000-0000-000000000001',
  cash: '50000000-0000-0000-0000-000000000001', income: '50000000-0000-0000-0000-000000000002',
  cash2: '50000000-0000-0000-0000-000000000003',
};

const fixtures = `
  insert into auth.users (id) values ('${ids.asha}'), ('${ids.ravi}'), ('${ids.guard}'), ('${ids.mgr}'), ('${ids.zoya}');
  insert into societies (id, name, state_code, city) values
    ('${ids.s1}', 'Green Meadows CHS', 'MH', 'Pune'), ('${ids.s2}', 'Sabarmati Residency', 'GJ', 'Ahmedabad');
  insert into units (id, society_id, number) values
    ('${ids.u101}', '${ids.s1}', '101'), ('${ids.u102}', '${ids.s1}', '102'), ('${ids.u201}', '${ids.s2}', '201');
  insert into memberships (society_id, unit_id, user_id, role, status) values
    ('${ids.s1}', '${ids.u101}', '${ids.asha}', 'owner', 'active'),
    ('${ids.s1}', '${ids.u102}', '${ids.ravi}', 'owner', 'active'),
    ('${ids.s1}', null, '${ids.guard}', 'guard', 'active'),
    ('${ids.s1}', null, '${ids.mgr}', 'committee', 'active'),
    ('${ids.s2}', '${ids.u201}', '${ids.zoya}', 'owner', 'active');
  insert into gates (id, society_id, name) values ('${ids.gate}', '${ids.s1}', 'Main gate');
  insert into invoices (society_id, unit_id, number, period_start, period_end, due_date, total_paise, status) values
    ('${ids.s1}', '${ids.u101}', 'INV-1', '2027-04-01', '2027-04-30', '2027-04-15', 345000, 'issued'),
    ('${ids.s1}', '${ids.u102}', 'INV-2', '2027-04-01', '2027-04-30', '2027-04-15', 345000, 'issued'),
    ('${ids.s1}', '${ids.u101}', 'INV-3', '2027-05-01', '2027-05-31', '2027-05-15', 345000, 'draft'),
    ('${ids.s2}', '${ids.u201}', 'INV-1', '2027-04-01', '2027-04-30', '2027-04-15', 280000, 'issued');
  insert into accounts (id, society_id, code, name, type) values
    ('${ids.cash}', '${ids.s1}', '1100', 'Bank', 'asset'),
    ('${ids.income}', '${ids.s1}', '4100', 'Maintenance income', 'income'),
    ('${ids.cash2}', '${ids.s2}', '1100', 'Bank', 'asset');
`;

/** Run `fn` inside a transaction as the given user (RLS applies), then roll back. */
async function as(userId, fn) {
  await db.query('begin');
  try {
    await db.query("select set_config('request.jwt.claim.sub', $1, true)", [userId]);
    await db.query('set local role authenticated');
    return await fn();
  } finally {
    await db.query('rollback');
  }
}
const rows = async (sql, params) => (await db.query(sql, params)).rows;

before(async () => {
  await server.initialise();
  await server.start();
  db = new pg.Client({ host: 'localhost', port, user: 'postgres', password: 'postgres', database: 'postgres' });
  await db.connect();
  await db.query(supabaseShim);
  for (const file of readdirSync(migrationsDir).filter((f) => f.endsWith('.sql')).sort()) {
    await db.query(readFileSync(join(migrationsDir, file), 'utf8'));
  }
  // Supabase grants table access to these roles by default; RLS then filters rows.
  await db.query('grant usage on schema public to authenticated, service_role; grant all on all tables in schema public to authenticated, service_role;');
  await db.query(readFileSync(join(here, '..', 'seed.sql'), 'utf8')); // the dev seed must stay valid
  await db.query(fixtures);
});

after(async () => {
  await db?.end();
  await server.stop();
  rmSync(dataDir, { recursive: true, force: true });
});

test('a resident sees only their own society', () =>
  as(ids.zoya, async () => {
    assert.deepEqual((await rows('select name from societies')).map((r) => r.name), ['Sabarmati Residency']);
    assert.deepEqual((await rows('select number from units')).map((r) => r.number), ['201']);
  }));

test('a resident sees only issued invoices for their own unit', () =>
  as(ids.asha, async () => {
    assert.deepEqual((await rows('select number from invoices')).map((r) => r.number), ['INV-1']);
  }));

test('the committee sees every invoice in its society, including drafts, and none elsewhere', () =>
  as(ids.mgr, async () => {
    const numbers = (await rows('select number, society_id from invoices order by number')).map((r) => r.society_id);
    assert.equal(numbers.length, 3);
    assert.ok(numbers.every((s) => s === ids.s1));
  }));

test('residents cannot record payments themselves', () =>
  as(ids.asha, async () => {
    await assert.rejects(
      db.query(`insert into payments (society_id, unit_id, amount_paise, method, status) values ($1, $2, 345000, 'cash', 'captured')`, [ids.s1, ids.u101]),
      /row-level security/,
    );
  }));

test('guard logs a visit; only that unit\'s resident can decide it', async () => {
  await db.query('begin');
  try {
    const sub = (id) => db.query("select set_config('request.jwt.claim.sub', $1, true)", [id]);
    await db.query('set local role authenticated');

    await sub(ids.guard);
    const [visit] = await rows(
      `insert into visits (society_id, unit_id, gate_id, visitor_name) values ($1, $2, $3, 'Courier') returning id`,
      [ids.s1, ids.u101, ids.gate],
    );

    await sub(ids.ravi); // neighbour: cannot see or decide it
    assert.equal((await rows('select id from visits')).length, 0);
    await db.query('savepoint s');
    await assert.rejects(db.query(`select decide_visit($1, 'approved')`, [visit.id]), /not for your unit/);
    await db.query('rollback to savepoint s');

    await sub(ids.asha); // direct UPDATE changes nothing: there is no resident update policy
    const upd = await db.query(`update visits set visitor_name = 'Changed' where id = $1`, [visit.id]);
    assert.equal(upd.rowCount, 0);

    // `select * from f()` calls f once; `select (f()).*` would call it once per column.
    const [decided] = await rows(`select * from decide_visit($1, 'approved')`, [visit.id]);
    assert.equal(decided.status, 'approved');
    assert.equal(decided.decided_by, ids.asha);
    assert.equal(decided.visitor_name, 'Courier');

    await db.query('savepoint s2');
    await assert.rejects(db.query(`select decide_visit($1, 'denied')`, [visit.id]), /already decided/);
    await db.query('rollback to savepoint s2');
  } finally {
    await db.query('rollback');
  }
});

test('a resident can raise a complaint for their unit but not a neighbour\'s', () =>
  as(ids.asha, async () => {
    await db.query(`insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Plumbing', 'Leak')`, [ids.s1, ids.u101]);
    await db.query('savepoint s');
    await assert.rejects(
      db.query(`insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Plumbing', 'Leak')`, [ids.s1, ids.u102]),
      /row-level security/,
    );
    await db.query('rollback to savepoint s');
  }));

test('a balanced journal entry posts, and it can never be edited', async () => {
  await db.query('begin');
  try {
    await db.query("select set_config('request.jwt.claim.sub', $1, true)", [ids.mgr]);
    await db.query('set local role authenticated');
    const [e] = await rows(`insert into journal_entries (society_id, memo) values ($1, 'April maintenance, 101') returning id`, [ids.s1]);
    await db.query(`insert into journal_lines (entry_id, account_id, unit_id, debit_paise) values ($1, $2, $3, 345000)`, [e.id, ids.cash, ids.u101]);
    await db.query(`insert into journal_lines (entry_id, account_id, credit_paise) values ($1, $2, 345000)`, [e.id, ids.income]);
    // Layer 1: RLS gives the committee no UPDATE or DELETE on the ledger at all.
    assert.equal((await db.query(`update journal_lines set debit_paise = 1 where entry_id = $1`, [e.id])).rowCount, 0);
    assert.equal((await db.query(`delete from journal_entries where id = $1`, [e.id])).rowCount, 0);
    // Layer 2: even a superuser (or the service role) is stopped by the trigger.
    await db.query('reset role');
    await db.query('savepoint s');
    await assert.rejects(db.query(`update journal_lines set debit_paise = 1 where entry_id = $1`, [e.id]), /cannot be changed/);
    await db.query('rollback to savepoint s');
    await db.query('commit');
  } catch (err) {
    await db.query('rollback');
    throw err;
  }
});

test('an unbalanced journal entry is rejected at commit', async () => {
  await db.query('begin');
  await db.query("select set_config('request.jwt.claim.sub', $1, true)", [ids.mgr]);
  await db.query('set local role authenticated');
  const [e] = await rows(`insert into journal_entries (society_id, memo) values ($1, 'Bad entry') returning id`, [ids.s1]);
  await db.query(`insert into journal_lines (entry_id, account_id, debit_paise) values ($1, $2, 100)`, [e.id, ids.cash]);
  await db.query(`insert into journal_lines (entry_id, account_id, credit_paise) values ($1, $2, 90)`, [e.id, ids.income]);
  await assert.rejects(db.query('commit'), /unbalanced/);
});

test('a manager cannot post to another society\'s accounts', () =>
  as(ids.mgr, async () => {
    const [e] = await rows(`insert into journal_entries (society_id, memo) values ($1, 'Cross-society') returning id`, [ids.s1]);
    await assert.rejects(
      db.query(`insert into journal_lines (entry_id, account_id, debit_paise) values ($1, $2, 100)`, [e.id, ids.cash2]),
      /row-level security/,
    );
  }));

test('the audit log records financial changes in an unbroken hash chain and cannot be edited', async () => {
  const log = await rows('select id, table_name, prev_hash, hash from audit_log order by id');
  assert.ok(log.some((r) => r.table_name === 'invoices'));
  assert.ok(log.some((r) => r.table_name === 'journal_entries'));
  for (let i = 1; i < log.length; i++) assert.equal(log[i].prev_hash, log[i - 1].hash);
  await assert.rejects(db.query('delete from audit_log'), /cannot be changed/);
});

test('only committee and admins can read the audit log', async () => {
  assert.equal(await as(ids.asha, async () => (await rows('select id from audit_log')).length), 0);
  assert.ok(await as(ids.mgr, async () => (await rows('select id from audit_log')).length) > 0);
});

test('retention: photos cleared after 90 days, visits deleted after 12 months', async () => {
  await db.query('begin');
  try {
    await db.query(`insert into visits (society_id, unit_id, visitor_name, photo_path, created_at) values
      ($1, $2, 'Old', 'p/old.jpg', now() - interval '13 months'),
      ($1, $2, 'Mid', 'p/mid.jpg', now() - interval '100 days'),
      ($1, $2, 'New', 'p/new.jpg', now() - interval '5 days')`, [ids.s1, ids.u101]);
    await db.query('select purge_expired_gate_data()');
    const left = await rows(`select visitor_name, photo_path from visits where visitor_name in ('Old','Mid','New') order by visitor_name`);
    assert.deepEqual(left, [{ visitor_name: 'Mid', photo_path: null }, { visitor_name: 'New', photo_path: 'p/new.jpg' }]);
  } finally {
    await db.query('rollback');
  }
});

// ---------------------------------------------------------------------------
// Sprint 1: society setup, Excel import, invites
// ---------------------------------------------------------------------------
const s1ids = {
  priya: '60000000-0000-0000-0000-000000000001', // sets up a new society
  meera: '60000000-0000-0000-0000-000000000002', // invited owner, phone stored the Supabase way (no +)
};
const importRows = [
  { block: 'A', number: '101', floor: 1, carpet_area_sqft: 850, unit_type: '2BHK',
    owner_name: 'Meera Joshi', owner_phone: '+919800000001', tenant_name: 'Arjun Rao', tenant_phone: '+919800000002',
    opening_balance_paise: 500000 },
  { block: 'A', number: '102', floor: 1, carpet_area_sqft: 900, owner_name: 'Kiran Shah', owner_phone: '+919800000003',
    opening_balance_paise: -120000 },
  { block: null, number: 'Shop 1', unit_type: 'shop' },
];

/** As `userId`, in a transaction that is COMMITTED (sprint-1 tests build on each other). */
async function commitAs(userId, fn) {
  await db.query('begin');
  try {
    await db.query("select set_config('request.jwt.claim.sub', $1, true)", [userId]);
    await db.query('set local role authenticated');
    const out = await fn();
    await db.query('commit');
    return out;
  } catch (err) {
    await db.query('rollback');
    throw err;
  }
}
let newSociety;

test('create_society makes the caller admin, with a main gate and a chart of accounts', async () => {
  await db.query(`insert into auth.users (id, phone) values ($1, '919811111111'), ($2, '919800000001')`, [s1ids.priya, s1ids.meera]);
  newSociety = await commitAs(s1ids.priya, async () =>
    (await rows(`select create_society('Sunrise Heights', 'gj', 'Ahmedabad') as id`))[0].id);
  await as(s1ids.priya, async () => {
    const [m] = await rows('select society_name, role, unit_label from my_memberships');
    assert.deepEqual(m, { society_name: 'Sunrise Heights', role: 'admin', unit_label: null });
    assert.equal((await rows('select id from gates where society_id = $1', [newSociety])).length, 1);
    assert.equal((await rows('select id from accounts where society_id = $1', [newSociety])).length, 14);
    assert.equal((await rows('select state_code from societies where id = $1', [newSociety]))[0].state_code, 'GJ');
  });
  await as(ids.zoya, async () => assert.equal((await rows('select id from societies where id = $1', [newSociety])).length, 0));
});

test('societies cannot be created by a direct insert', () =>
  as(s1ids.priya, async () => {
    await assert.rejects(db.query(`insert into societies (name, state_code, city) values ('X', 'MH', 'Pune')`), /row-level security/);
  }));

test('import creates blocks, flats, invites and opening balances', async () => {
  const result = await commitAs(s1ids.priya, async () =>
    (await rows('select import_units($1, $2) as r', [newSociety, JSON.stringify(importRows)]))[0].r);
  assert.deepEqual(result, { blocks_created: 1, units_created: 3, units_updated: 0, invites: 3, opening_balances_posted: 2 });

  await as(s1ids.priya, async () => {
    const roster = await rows('select block, number, owners, tenants, pending_invites::int from unit_roster where society_id = $1 order by number', [newSociety]);
    assert.deepEqual(roster, [
      { block: 'A', number: '101', owners: 'Meera Joshi', tenants: 'Arjun Rao', pending_invites: 2 },
      { block: 'A', number: '102', owners: 'Kiran Shah', tenants: null, pending_invites: 1 },
      { block: null, number: 'Shop 1', owners: null, tenants: null, pending_invites: 0 },
    ]);
    // Flat A-101 owes ₹5,000; A-102 paid ₹1,200 in advance.
    const dues = await rows(`
      select u.number, sum(l.debit_paise - l.credit_paise)::bigint as due
      from journal_lines l join accounts a on a.id = l.account_id join units u on u.id = l.unit_id
      where a.society_id = $1 and a.code = '1200' group by u.number order by u.number`, [newSociety]);
    assert.deepEqual(dues, [{ number: '101', due: '500000' }, { number: '102', due: '-120000' }]);
  });
});

test('importing the same sheet again changes nothing twice', async () => {
  const changed = importRows.map((r) => (r.number === '101' ? { ...r, carpet_area_sqft: 875 } : r));
  const result = await commitAs(s1ids.priya, async () =>
    (await rows('select import_units($1, $2) as r', [newSociety, JSON.stringify(changed)]))[0].r);
  assert.deepEqual(result, { blocks_created: 0, units_created: 0, units_updated: 3, invites: 3, opening_balances_posted: 0 });
  await as(s1ids.priya, async () => {
    assert.equal((await rows('select id from member_invites where society_id = $1', [newSociety])).length, 3);
    assert.equal((await rows(`select carpet_area_sqft from units where society_id = $1 and number = '101'`, [newSociety]))[0].carpet_area_sqft, '875.00');
  });
});

test('one bad row rejects the whole import', () =>
  as(s1ids.priya, async () => {
    const bad = [{ block: 'B', number: '201' }, { block: 'B', number: '202', owner_phone: '+911234' }];
    await assert.rejects(db.query('select import_units($1, $2)', [newSociety, JSON.stringify(bad)]), /row 2: owner mobile/);
  }).then(() => as(s1ids.priya, async () =>
    assert.equal((await rows(`select id from blocks where society_id = $1 and name = 'B'`, [newSociety])).length, 0))));

test('only managers can import, and only into their own society', async () => {
  await as(ids.asha, async () => {
    await assert.rejects(db.query('select import_units($1, $2)', [ids.s1, JSON.stringify(importRows)]), /only the committee or manager/);
  });
  await as(s1ids.priya, async () => {
    await assert.rejects(db.query('select import_units($1, $2)', [ids.s1, JSON.stringify(importRows)]), /only the committee or manager/);
  });
});

test('an invited owner claims their flat on first login', async () => {
  const claimed = await commitAs(s1ids.meera, async () => (await rows('select claim_invites() as n'))[0].n);
  assert.equal(claimed, 1);
  await as(s1ids.meera, async () => {
    assert.deepEqual(await rows('select society_name, unit_label, role from my_memberships'),
      [{ society_name: 'Sunrise Heights', unit_label: 'A-101', role: 'owner' }]);
    // As a resident she sees her society's flats, and invites only for her own flat.
    assert.equal((await rows('select id from units where society_id = $1', [newSociety])).length, 3);
    assert.deepEqual((await rows('select role, status from member_invites order by role')),
      [{ role: 'owner', status: 'claimed' }, { role: 'tenant', status: 'pending' }]);
  });
  assert.equal(await commitAs(s1ids.meera, async () => (await rows('select claim_invites() as n'))[0].n), 0);
});

test('internal functions cannot be called through the API', async () => {
  for (const [role, user] of [['anon', null], ['authenticated', ids.mgr]]) {
    for (const sql of [`select seed_chart_of_accounts('${ids.s2}')`, 'select purge_expired_gate_data()']) {
      await db.query('begin');
      try {
        if (user) await db.query("select set_config('request.jwt.claim.sub', $1, true)", [user]);
        await db.query(`set local role ${role}`);
        await assert.rejects(db.query(sql), /permission denied/, `${role}: ${sql}`);
      } finally {
        await db.query('rollback');
      }
    }
  }
});

test('logged-out visitors cannot call any app function', async () => {
  for (const sql of [
    "select create_society('X', 'MH', 'Pune')",
    "select claim_invites()",
    `select import_units('${ids.s1}', '[]')`,
    `select decide_visit('${ids.s1}', 'approved')`,
  ]) {
    await db.query('begin');
    try {
      await db.query('set local role anon');
      await assert.rejects(db.query(sql), /permission denied/, sql);
    } finally {
      await db.query('rollback');
    }
  }
});

// ---------------------------------------------------------------------------
// Sprint 2
// ---------------------------------------------------------------------------
test('a row cannot pair a flat from one society with a different society id', () =>
  as(ids.asha, async () => {
    // Asha lives in 101 (society 1). Tickets are already safe (the policy checks membership).
    await db.query('savepoint s0');
    await assert.rejects(
      db.query(`insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Plumbing', 'Leak')`, [ids.s2, ids.u101]),
      /row-level security|foreign key/,
    );
    await db.query('rollback to savepoint s0');
    // A guest pass for 101 filed under society 2 would show up at society 2's gate.
    await db.query('savepoint s');
    await assert.rejects(
      db.query(`insert into visitor_passes (society_id, unit_id, guest_name, valid_until) values ($1, $2, 'X', now() + interval '1 day')`, [ids.s2, ids.u101]),
      /row-level security|foreign key/,
    );
    await db.query('rollback to savepoint s');
  }));

const s2ids = {
  tara: '70000000-0000-0000-0000-000000000001', // becomes tenant of 101
  dev: '70000000-0000-0000-0000-000000000002', // family of 101, needs committee approval
};
const one = async (sql, params) => (await rows(sql, params))[0];

test('an owner adds a tenant; nobody else can add people to that flat', async () => {
  await db.query(`insert into auth.users (id, phone) values ($1, '919811100001'), ($2, '919811100002')`, [s2ids.tara, s2ids.dev]);
  const inv = await commitAs(ids.asha, () =>
    one(`select * from invite_member($1, '+919811100001', 'Tara Kulkarni', 'tenant')`, [ids.u101]));
  assert.equal(inv.status, 'pending');
  // Asking again returns the same invite.
  assert.equal((await commitAs(ids.asha, () => one(`select id from invite_member($1, '+919811100001', 'Tara', 'tenant')`, [ids.u101]))).id, inv.id);

  for (const [user, sql, why] of [
    [ids.asha, `select invite_member('${ids.u101}', '+919811100009', 'X', 'owner')`, /cannot add a owner/],
    [ids.ravi, `select invite_member('${ids.u101}', '+919811100009', 'X', 'family')`, /cannot add a family/],
    [ids.guard, `select invite_member('${ids.u101}', '+919811100009', 'X', 'family')`, /cannot add a family/],
    [ids.asha, `select invite_member('${ids.u101}', '12345', 'X', 'family')`, /not a valid Indian mobile/],
  ]) {
    await as(user, () => assert.rejects(db.query(sql), why));
  }
});

test('the tenant joins, can add family but not another tenant, and cannot remove the owner', async () => {
  assert.equal(await commitAs(s2ids.tara, async () => (await one('select claim_invites() as n')).n), 1);
  await as(s2ids.tara, async () => {
    assert.equal((await one('select full_name from profiles where id = auth.uid()')).full_name, 'Tara Kulkarni');
    const people = await rows('select kind, role, full_name, is_me, can_remove from unit_people($1) order by role', [ids.u101]);
    assert.deepEqual(people.map((p) => [p.role, p.is_me, p.can_remove]), [['owner', false, false], ['tenant', true, true]]);
    await db.query('savepoint s');
    await assert.rejects(db.query(`select invite_member($1, '+919811100008', 'X', 'tenant')`, [ids.u101]), /cannot add a tenant/);
    await db.query('rollback to savepoint s');
    const asha = await one(`select id from memberships where unit_id = $1 and role = 'owner'`, [ids.u101]);
    await assert.rejects(db.query('select remove_member($1)', [asha.id]), /not yours to remove/);
  });
});

test('with committee approval on, people residents add wait until the committee approves', async () => {
  await commitAs(ids.mgr, () => db.query('update societies set require_member_approval = true where id = $1', [ids.s1]));
  const inv = await commitAs(ids.asha, () => one(`select * from invite_member($1, '+919811100002', 'Dev', 'family')`, [ids.u101]));
  assert.equal(inv.status, 'awaiting_approval');

  // Dev logs in before approval: nothing to claim yet.
  assert.equal(await commitAs(s2ids.dev, async () => (await one('select claim_invites() as n')).n), 0);

  await as(ids.mgr, async () => {
    assert.deepEqual(await rows('select unit_label, full_name, role from invites_awaiting_approval'),
      [{ unit_label: '101', full_name: 'Dev', role: 'family' }]);
  });
  await as(ids.asha, () => assert.rejects(db.query('select review_invite($1, true)', [inv.id]), /not your society/));
  await commitAs(ids.mgr, () => db.query('select review_invite($1, true)', [inv.id]));
  assert.equal(await commitAs(s2ids.dev, async () => (await one('select claim_invites() as n')).n), 1);

  // Managers adding people skip the approval step.
  const direct = await commitAs(ids.mgr, () => one(`select status from invite_member($1, '+919811100007', 'Ira', 'family')`, [ids.u102]));
  assert.equal(direct.status, 'pending');
  await commitAs(ids.mgr, () => db.query('update societies set require_member_approval = false where id = $1', [ids.s1]));
});

test('the owner removes the tenant, who then loses access', async () => {
  const tara = await as(ids.asha, () => one(`select id from memberships where unit_id = $1 and role = 'tenant'`, [ids.u101]));
  await commitAs(ids.asha, () => db.query('select remove_member($1)', [tara.id]));
  await as(s2ids.tara, async () => {
    assert.equal((await rows('select id from my_memberships')).length, 0);
    assert.equal((await rows('select id from invoices')).length, 0);
  });
});

test('vehicles: the flat manages them, guards can read them, other flats and societies cannot', async () => {
  await commitAs(ids.asha, () =>
    db.query(`insert into vehicles (society_id, unit_id, number, kind, make_model) values ($1, $2, 'MH12AB1234', 'car', 'Maruti Swift')`, [ids.s1, ids.u101]));
  await as(ids.asha, async () => {
    for (const bad of ['mh12ab1234', 'MH 12 AB 1234', 'HELLO']) {
      await db.query('savepoint s');
      await assert.rejects(
        db.query(`insert into vehicles (society_id, unit_id, number) values ($1, $2, $3)`, [ids.s1, ids.u101, bad]), /check constraint/, bad);
      await db.query('rollback to savepoint s');
    }
    await db.query(`insert into vehicles (society_id, unit_id, number, kind) values ($1, $2, '22BH1234AA', 'two_wheeler')`, [ids.s1, ids.u101]);
    await db.query('savepoint s');
    await assert.rejects(db.query(`insert into vehicles (society_id, unit_id, number) values ($1, $2, 'MH12AB1234')`, [ids.s1, ids.u101]), /duplicate key/);
    await db.query('rollback to savepoint s');
    await assert.rejects(db.query(`insert into vehicles (society_id, unit_id, number) values ($1, $2, 'GJ01CD5678')`, [ids.s2, ids.u101]), /row-level security|foreign key/);
  });
  await as(ids.guard, async () => assert.deepEqual((await rows('select number from vehicles')).map((r) => r.number), ['MH12AB1234']));
  await as(ids.ravi, async () => assert.equal((await rows('select id from vehicles')).length, 0));
  await as(ids.zoya, async () => assert.equal((await rows('select id from vehicles')).length, 0));
  await as(ids.guard, () => assert.rejects(
    db.query(`insert into vehicles (society_id, unit_id, number) values ($1, $2, 'MH14XY0001')`, [ids.s1, ids.u101]), /row-level security/));
});

test('directory: nobody is listed until they choose, and phone numbers are a separate choice', async () => {
  await db.query(`insert into profiles (id, full_name, phone) values ($1, 'Asha Patil', '+919800000101'), ($2, 'Ravi Shah', '+919800000102')
                  on conflict (id) do update set full_name = excluded.full_name, phone = excluded.phone`, [ids.asha, ids.ravi]);
  await as(ids.asha, async () => assert.equal((await rows('select * from society_directory($1)', [ids.s1])).length, 0));

  const mine = async (user) => (await as(user, () => one(`select id from memberships where user_id = auth.uid() and unit_id is not null`))).id;
  const ashaM = await mine(ids.asha);
  const raviM = await mine(ids.ravi);
  await commitAs(ids.asha, () => db.query('select set_directory_visibility($1, true, false)', [ashaM]));
  await commitAs(ids.ravi, () => db.query('select set_directory_visibility($1, true, true)', [raviM]));

  await as(ids.asha, async () => {
    assert.deepEqual(await rows('select full_name, unit_label, phone from society_directory($1)', [ids.s1]), [
      { full_name: 'Asha Patil', unit_label: '101', phone: null },
      { full_name: 'Ravi Shah', unit_label: '102', phone: '+919800000102' },
    ]);
    // Asha cannot change Ravi's setting.
    await assert.rejects(db.query('select set_directory_visibility($1, false, false)', [raviM]), /membership not found/);
  });
  // Phone without being listed is stored as hidden.
  await commitAs(ids.ravi, () => db.query('select set_directory_visibility($1, false, true)', [raviM]));
  await as(ids.asha, async () => assert.deepEqual((await rows('select full_name from society_directory($1)', [ids.s1])).map((r) => r.full_name), ['Asha Patil']));

  await as(ids.guard, () => assert.rejects(db.query('select * from society_directory($1)', [ids.s1]), /only residents/));
  await as(ids.zoya, () => assert.rejects(db.query('select * from society_directory($1)', [ids.s1]), /only residents/));
});

test('invite SMS: each invite is sent once, reminders are rate-limited, and only managers can send', async () => {
  const link = 'https://aangan.example/get';
  const first = await commitAs(ids.mgr, () => rows('select * from invites_to_send($1, $2)', [ids.s1, link]));
  // Ira (pending, never sent) is the only one; Tara's and Dev's invites were claimed.
  assert.equal(first.length, 1);
  assert.equal(first[0].phone, '+919811100007');
  assert.equal(first[0].message, `Dear Ira, Green Meadows CHS has added you to Aangan for flat 102. Download the app and log in with this mobile number: ${link}`);

  // Nothing new to send; a reminder inside 24 hours is held back.
  assert.equal((await commitAs(ids.mgr, () => rows('select * from invites_to_send($1, $2)', [ids.s1, link]))).length, 0);
  assert.equal((await commitAs(ids.mgr, () => rows('select * from invites_to_send($1, $2, $3)', [ids.s1, link, [first[0].invite_id]]))).length, 0);
  await db.query(`update member_invites set sent_at = now() - interval '25 hours' where id = $1`, [first[0].invite_id]);
  assert.equal((await commitAs(ids.mgr, () => rows('select * from invites_to_send($1, $2, $3)', [ids.s1, link, [first[0].invite_id]]))).length, 1);

  await as(ids.mgr, async () => {
    const r = await one('select unsent_invites::int, pending_invites::int from unit_roster where id = $1', [ids.u102]);
    assert.deepEqual(r, { unsent_invites: 0, pending_invites: 1 });
  });
  await as(ids.asha, () => assert.rejects(db.query('select * from invites_to_send($1, $2)', [ids.s1, link]), /only the committee/));
  await as(ids.mgr, () => assert.rejects(db.query(`select record_invite_send_error($1, 'x')`, [first[0].invite_id]), /permission denied/));
});

// ---------------------------------------------------------------------------
// Sprint 3: gate visits, push tokens, visitor photos
// ---------------------------------------------------------------------------
const s3 = { guard2: '80000000-0000-0000-0000-000000000001', gate2: '80000000-0000-0000-0000-0000000000g2'.replace('g2', '02') };

async function logVisit(name = 'Courier', extra = {}) {
  return commitAs(ids.guard, () => one(
    `insert into visits (society_id, unit_id, gate_id, visitor_name, purpose, kind) values ($1, $2, $3, $4, $5, $6) returning *`,
    [ids.s1, extra.unit ?? ids.u101, extra.gate ?? ids.gate, name, extra.purpose ?? 'Parcel', extra.kind ?? 'delivery']));
}

test('a guard logs visits only as pending, only at their own society\'s gates, and cannot edit them directly', async () => {
  await db.query(`insert into auth.users (id) values ($1)`, [s3.guard2]);
  await db.query(`insert into memberships (society_id, user_id, role, status) values ($1, $2, 'guard', 'active')`, [ids.s2, s3.guard2]);
  await db.query(`insert into gates (id, society_id, name) values ($1, $2, 'Sabarmati main')`, [s3.gate2, ids.s2]);

  const v = await logVisit();
  assert.equal(v.status, 'pending');
  assert.equal(v.logged_by, ids.guard);

  await as(ids.guard, async () => {
    for (const [sql, params, why] of [
      [`insert into visits (society_id, unit_id, gate_id, visitor_name) values ($1, $2, $3, 'X')`, [ids.s1, ids.u101, s3.gate2], /foreign key|gate not found/],
      [`insert into visits (society_id, unit_id, visitor_name) values ($1, $2, 'X')`, [ids.s2, ids.u201], /row-level security/],
    ]) {
      await db.query('savepoint s');
      await assert.rejects(db.query(sql, params), why, sql);
      await db.query('rollback to savepoint s');
    }
    assert.equal((await db.query(`update visits set status = 'approved' where id = $1`, [v.id])).rowCount, 0);
    // Claiming a visit is already approved is ignored: it starts as waiting.
    const forced = await one(`insert into visits (society_id, unit_id, visitor_name, status, decision_channel)
                              values ($1, $2, 'X', 'approved', 'app') returning status, decision_channel`, [ids.s1, ids.u101]);
    assert.deepEqual(forced, { status: 'pending', decision_channel: null });
  });
});

test('resident approves in the app, then the guard lets the visitor in and out', async () => {
  const v = await logVisit('Swiggy');
  const decided = await commitAs(ids.asha, () => one(`select * from decide_visit($1, 'approved')`, [v.id]));
  assert.equal(decided.decision_channel, 'app');

  // Cannot skip steps.
  await as(ids.guard, () => assert.rejects(db.query(`select guard_visit_action($1, 'exit')`, [v.id]), /cannot exit a visit that is approved/));
  const inside = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'let_in')`, [v.id]));
  assert.equal(inside.status, 'inside');
  assert.ok(inside.entered_at);
  const out = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'exit')`, [v.id]));
  assert.equal(out.status, 'exited');
  assert.ok(out.exited_at);

  // Another society's guard, and residents, cannot act at this gate.
  for (const user of [s3.guard2, ids.asha]) {
    await as(user, () => assert.rejects(db.query(`select guard_visit_action($1, 'exit')`, [v.id]), /not found at your gate/));
  }
  await as(ids.guard, () => assert.rejects(db.query(`select guard_visit_action($1, 'teleport')`, [v.id]), /unknown action/));
});

test('when the resident answers by phone, the guard records it, and it says so', async () => {
  const v = await logVisit('Plumber', { purpose: 'Repair', kind: 'service' });
  const r = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'approved_by_call')`, [v.id]));
  assert.deepEqual([r.status, r.decided_by, r.decision_channel], ['approved', ids.guard, 'guard_call']);
  // Too late for the resident to change it in the app.
  await as(ids.asha, () => assert.rejects(db.query(`select decide_visit($1, 'denied')`, [v.id]), /already decided/));

  const gone = await logVisit('Salesman', { purpose: 'Sales', kind: 'guest' });
  assert.equal((await commitAs(ids.guard, () => one(`select status from guard_visit_action($1, 'cancel')`, [gone.id]))).status, 'expired');
});

test('push tokens: each person sees only their own, and a shared device moves to its latest user', async () => {
  await commitAs(ids.asha, () => db.query(`select register_push_token('tok-asha-phone', 'android')`));
  await commitAs(ids.ravi, () => db.query(`select register_push_token('tok-shared-tablet', 'android')`));
  await as(ids.asha, async () => assert.deepEqual((await rows('select token from push_tokens')).map((r) => r.token), ['tok-asha-phone']));
  await commitAs(ids.asha, () => db.query(`select register_push_token('tok-shared-tablet', 'android')`));
  await as(ids.ravi, async () => assert.equal((await rows('select token from push_tokens')).length, 0));
  await as(ids.asha, () => assert.rejects(db.query(`insert into push_tokens (token, user_id, platform) values ('x', $1, 'ios')`, [ids.asha]), /row-level security/));
});

test('notification targets are the flat\'s current residents with their devices, for the service role only', async () => {
  const v = await logVisit('Amazon');
  await db.query('begin');
  try {
    await db.query('set local role service_role');
    const targets = await rows('select user_id, tokens from visit_notification_targets($1) order by user_id', [v.id]);
    // Asha (owner) and Dev (family) live in 101; Tara was removed; Ravi lives in 102.
    assert.deepEqual(targets.map((t) => t.user_id).sort(), [ids.asha, s2ids.dev].sort());
    assert.deepEqual(targets.find((t) => t.user_id === ids.asha).tokens.sort(), ['tok-asha-phone', 'tok-shared-tablet']);
  } finally {
    await db.query('rollback');
  }
  await as(ids.guard, () => assert.rejects(db.query('select * from visit_notification_targets($1)', [v.id]), /permission denied/));
});

test('visitor photos: guards upload to their own society; the visited flat can see its photo, neighbours cannot', async () => {
  const v = await logVisit('Photo visitor');
  const path = `${ids.s1}/${v.id}.jpg`;
  await commitAs(ids.guard, () => db.query(`insert into storage.objects (bucket_id, name) values ('visitor-photos', $1)`, [path]));
  await db.query('update visits set photo_path = $1 where id = $2', [path, v.id]);

  await as(ids.guard, async () => {
    for (const bad of [`${ids.s2}/x.jpg`, 'not-a-uuid/x.jpg', 'x.jpg']) {
      await db.query('savepoint s');
      await assert.rejects(db.query(`insert into storage.objects (bucket_id, name) values ('visitor-photos', $1)`, [bad]), /row-level security/, bad);
      await db.query('rollback to savepoint s');
    }
  });
  const sees = (user) => as(user, async () => (await rows(`select name from storage.objects where bucket_id = 'visitor-photos'`)).length);
  assert.equal(await sees(ids.asha), 1);
  assert.equal(await sees(ids.mgr), 1);
  assert.equal(await sees(ids.ravi), 0);
  assert.equal(await sees(s3.guard2), 0);
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into storage.objects (bucket_id, name) values ('visitor-photos', $1)`, [`${ids.s1}/fake.jpg`]), /row-level security/));
});

// ---------------------------------------------------------------------------
// Sprint 4: passes, offline replay, delivery rules, parcels, daily help
// ---------------------------------------------------------------------------
const hours = (h) => new Date(Date.now() + h * 3600_000).toISOString();
let s4 = {};

test('residents create passes for their own flat only, within sensible limits', async () => {
  const pass = await commitAs(ids.asha, () => one(
    `select * from create_pass($1, 'Kavita', '+919800000055', 'guest', now(), now() + interval '1 day', 1)`, [ids.u101]));
  assert.match(pass.code, /^[0-9]{6}$/);
  s4.pass = pass;

  for (const [user, args, why] of [
    [ids.ravi, `'${ids.u101}', 'X', null, 'guest', now(), now() + interval '1 day', 1`, /your own flat/],
    [ids.asha, `'${ids.u101}', 'X', null, 'guest', now(), now() + interval '100 days', null`, /at most 90 days/],
    [ids.asha, `'${ids.u101}', 'X', null, 'guest', now() - interval '2 days', now() - interval '1 day', 1`, /in the future/],
    [ids.asha, `'${ids.u101}', 'X', '12345', 'guest', now(), now() + interval '1 day', 1`, /not a valid Indian mobile/],
    [ids.asha, `'${ids.u101}', 'X', null, 'guest', now(), now() + interval '1 day', 0`, /between 1 and 1000/],
  ]) {
    await as(user, () => assert.rejects(db.query(`select create_pass(${args})`), why));
  }
  // Direct inserts are no longer allowed (codes must be unique).
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into visitor_passes (society_id, unit_id, guest_name, valid_until) values ($1, $2, 'X', now() + interval '1 day')`, [ids.s1, ids.u101]),
    /row-level security/));
  await as(ids.ravi, async () => assert.equal((await rows('select id from visitor_passes where id = $1', [pass.id])).length, 0));
  await as(ids.guard, async () => assert.equal((await rows('select id from visitor_passes where id = $1', [pass.id])).length, 1));
});

test('guard accepts a code once; a retry from the device returns the same entry', async () => {
  const c1 = '90000000-0000-0000-0000-000000000001';
  const v = await commitAs(ids.guard, () => one(`select * from use_pass($1, $2, $3)`, [ids.s1, s4.pass.code, c1]));
  assert.deepEqual([v.status, v.decision_channel, v.unit_id, v.visitor_name, v.over_limit], ['inside', 'pre_approved', ids.u101, 'Kavita', false]);

  const again = await commitAs(ids.guard, () => one(`select * from use_pass($1, $2, $3)`, [ids.s1, s4.pass.code, c1]));
  assert.equal(again.id, v.id);
  await as(ids.guard, async () => assert.equal((await one('select uses from visitor_passes where id = $1', [s4.pass.id])).uses, 1));

  await as(ids.guard, () => assert.rejects(
    db.query(`select use_pass($1, $2, gen_random_uuid())`, [ids.s1, s4.pass.code]), /already been used/));
  await as(ids.guard, () => assert.rejects(db.query(`select use_pass($1, '000000', gen_random_uuid())`, [ids.s1]), /not valid now/));
  await as(s3.guard2, () => assert.rejects(
    db.query(`select use_pass($1, $2, gen_random_uuid())`, [ids.s1, s4.pass.code]), /only guards of this society/));
});

test('offline entries sync with the time they happened, even past the use limit or a later cancellation', async () => {
  const pass = await commitAs(ids.asha, () => one(
    `select * from create_pass($1, 'Uncle', null, 'guest', now() - interval '1 minute', now() + interval '1 day', 1)`, [ids.u101]));
  // Two gates were offline and both let Uncle in.
  const a = await commitAs(ids.guard, () => one(`select * from use_pass($1, $2, gen_random_uuid(), $3, true)`, [ids.s1, pass.code, hours(0)]));
  const b = await commitAs(ids.guard, () => one(`select * from use_pass($1, $2, gen_random_uuid(), $3, true)`, [ids.s1, pass.code, hours(0)]));
  assert.deepEqual([a.over_limit, b.over_limit], [false, true]);

  // Cancelled now, but the offline entry happened before that.
  const p2 = await commitAs(ids.asha, () => one(
    `select * from create_pass($1, 'Cousin', null, 'guest', now() - interval '3 hours', now() + interval '1 day', null)`, [ids.u101]));
  await commitAs(ids.asha, () => db.query('select revoke_pass($1)', [p2.id]));
  const early = await commitAs(ids.guard, () => one(`select * from use_pass($1, $2, gen_random_uuid(), $3, true)`, [ids.s1, p2.code, hours(-1)]));
  assert.equal(early.status, 'inside');
  await as(ids.guard, () => assert.rejects(db.query(`select use_pass($1, $2, gen_random_uuid())`, [ids.s1, p2.code]), /not valid now/));
  await as(ids.guard, () => assert.rejects(
    db.query(`select use_pass($1, $2, gen_random_uuid(), $3, true)`, [ids.s1, p2.code, hours(-48)]), /out of range/));
  await as(ids.ravi, () => assert.rejects(db.query('select revoke_pass($1)', [pass.id]), /not found/));
});

test('delivery rules answer for the flat; guards cannot set the outcome themselves', async () => {
  await as(ids.ravi, () => assert.rejects(db.query(`select set_delivery_rule($1, 'allow_in')`, [ids.u101]), /owner or tenant/));
  await as(s2ids.dev, () => assert.rejects(db.query(`select set_delivery_rule($1, 'allow_in')`, [ids.u101]), /owner or tenant/));
  await commitAs(ids.asha, () => db.query(`select set_delivery_rule($1, 'leave_at_gate')`, [ids.u101]));

  const parcel = await commitAs(ids.guard, () => one(
    `insert into visits (society_id, unit_id, visitor_name, kind) values ($1, $2, 'Amazon', 'delivery') returning *`, [ids.s1, ids.u101]));
  assert.deepEqual([parcel.status, parcel.decision_channel], ['left_at_gate', 'household_rule']);
  const guest = await commitAs(ids.guard, () => one(
    `insert into visits (society_id, unit_id, visitor_name, kind) values ($1, $2, 'Friend', 'guest') returning *`, [ids.s1, ids.u101]));
  assert.equal(guest.status, 'pending');
  s4.parcel = parcel;

  await as(ids.guard, () => assert.rejects(
    db.query(`insert into visits (society_id, unit_id, visitor_name, kind, collected_at) values ($1, $2, 'X', 'delivery', now())`, [ids.s1, ids.u101]),
    /row-level security/));
  await commitAs(ids.asha, () => db.query(`select set_delivery_rule($1, 'ask')`, [ids.u101]));
});

test('parcels are handed over once; guard actions can be retried safely', async () => {
  const first = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'parcel_collected')`, [s4.parcel.id]));
  assert.ok(first.collected_at);
  const again = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'parcel_collected')`, [s4.parcel.id]));
  assert.equal(String(again.collected_at), String(first.collected_at));

  const v = await logVisit('Retry test');
  await commitAs(ids.guard, () => db.query(`select guard_visit_action($1, 'approved_by_call')`, [v.id]));
  await commitAs(ids.guard, () => db.query(`select guard_visit_action($1, 'let_in')`, [v.id]));
  const retried = await commitAs(ids.guard, () => one(`select * from guard_visit_action($1, 'let_in')`, [v.id]));
  assert.equal(retried.status, 'inside');
  await as(ids.guard, () => assert.rejects(db.query(`select guard_visit_action($1, 'parcel_collected')`, [v.id]), /only parcels/));
});

test('daily help: one record and code per person across flats; the committee verifies', async () => {
  const sunita = await commitAs(ids.asha, () => one(`select * from add_daily_help($1, 'Sunita', '+919900000001', 'maid')`, [ids.u101]));
  assert.match(sunita.entry_code, /^[0-9]{6}$/);
  assert.notEqual(sunita.entry_code, s4.pass.code);
  const same = await commitAs(ids.ravi, () => one(`select * from add_daily_help($1, 'Sunita Bai', '+919900000001', 'cook')`, [ids.u102]));
  assert.equal(same.id, sunita.id);
  s4.sunita = sunita;

  await as(ids.asha, () => assert.rejects(db.query(`select add_daily_help($1, 'X', null, 'maid')`, [ids.u102]), /your own flat/));
  await as(ids.asha, () => assert.rejects(db.query(`select set_police_verification($1, 'verified')`, [sunita.id]), /not found in your society/));
  await commitAs(ids.mgr, () => db.query(`select set_police_verification($1, 'verified')`, [sunita.id]));
  await as(ids.asha, async () => assert.equal((await one('select police_verification from staff where id = $1', [sunita.id])).police_verification, 'verified'));
  await as(ids.zoya, async () => assert.equal((await rows('select id from staff')).length, 0));
});

test('staff check in and out by code; employers see attendance, others do not', async () => {
  const cin = '91000000-0000-0000-0000-000000000001';
  const cout = '91000000-0000-0000-0000-000000000002';
  const inV = await commitAs(ids.guard, () => one(`select * from staff_check($1, $2, 'in', $3)`, [ids.s1, s4.sunita.entry_code, cin]));
  assert.deepEqual([inV.status, inV.kind, inV.staff_id, inV.unit_id], ['inside', 'daily_help', s4.sunita.id, null]);
  const outV = await commitAs(ids.guard, () => one(`select * from staff_check($1, $2, 'out', $3)`, [ids.s1, s4.sunita.entry_code, cout]));
  assert.equal(outV.id, inV.id);
  assert.equal(outV.status, 'exited');
  // Retried check-out: same visit, nothing new.
  assert.equal((await commitAs(ids.guard, () => one(`select * from staff_check($1, $2, 'out', $3)`, [ids.s1, s4.sunita.entry_code, cout]))).id, inV.id);

  for (const [user, n] of [[ids.asha, 1], [ids.ravi, 1], [s2ids.dev, 1], [ids.mgr, 1], [s3.guard2, 0], [ids.zoya, 0]]) {
    await as(user, async () => assert.equal(
      (await rows('select id from visits where staff_id = $1', [s4.sunita.id])).length, n, `user ${user}`));
  }
});

test('the guard device can download live passes and staff for offline use; residents cannot', async () => {
  const snap = await as(ids.guard, async () => (await one('select gate_offline_snapshot($1) as s', [ids.s1])).s);
  assert.ok(snap.passes.every((p) => p.code && p.unit_label));
  assert.ok(!snap.passes.some((p) => p.id === s4.pass.id), 'used-up passes are left out');
  const sunita = snap.staff.find((s) => s.id === s4.sunita.id);
  assert.deepEqual([sunita.code, sunita.police_verification, sunita.inside, sunita.units], [s4.sunita.entry_code, 'verified', false, ['101', '102']]);
  await as(ids.asha, () => assert.rejects(db.query('select gate_offline_snapshot($1)', [ids.s1]), /only guards/));
});

test('staff photos: guards upload; employers see them; other societies do not', async () => {
  const path = `${ids.s1}/${s4.sunita.id}.jpg`;
  await commitAs(ids.guard, async () => {
    await db.query(`insert into storage.objects (bucket_id, name) values ('staff-photos', $1)`, [path]);
    await db.query('select set_staff_photo($1, $2)', [s4.sunita.id, path]);
  });
  await as(ids.guard, () => assert.rejects(db.query('select set_staff_photo($1, $2)', [s4.sunita.id, `${ids.s2}/x.jpg`]), /not found/));
  const sees = (user) => as(user, async () => (await rows(`select id from storage.objects where bucket_id = 'staff-photos'`)).length);
  assert.equal(await sees(ids.asha), 1);
  assert.equal(await sees(ids.zoya), 0);
  assert.equal(await sees(s3.guard2), 0);
});

test('when no flat employs them any more, their code stops working', async () => {
  await commitAs(ids.asha, () => db.query('select remove_daily_help($1, $2)', [s4.sunita.id, ids.u101]));
  await as(ids.guard, async () => assert.ok(
    (await one(`select * from staff_check($1, $2, 'in', gen_random_uuid())`, [ids.s1, s4.sunita.entry_code])).id));
  await commitAs(ids.ravi, () => db.query('select remove_daily_help($1, $2)', [s4.sunita.id, ids.u102]));
  await as(ids.guard, () => assert.rejects(
    db.query(`select staff_check($1, $2, 'in', gen_random_uuid())`, [ids.s1, s4.sunita.entry_code]), /not valid now/));
});

test('nobody outside a flat can cancel its invites, even ones created without an inviter', async () => {
  const [inv] = await rows(`insert into member_invites (society_id, unit_id, phone, role, invited_by)
                            values ($1, $2, '+919811100055', 'family', null) returning id`, [ids.s1, ids.u101]);
  await as(ids.ravi, () => assert.rejects(db.query('select cancel_invite($1)', [inv.id]), /not yours to cancel/));
  await commitAs(ids.asha, () => db.query('select cancel_invite($1)', [inv.id]));
});

// ---------------------------------------------------------------------------
// Sprint 5: gate rules, vehicle logs, SOS and alarms, retention, SMS fallback
// ---------------------------------------------------------------------------
const s5 = {};

test('gate rules: a service gate takes deliveries but not guests or vehicles; closed gates take nobody', async () => {
  s5.service = (await commitAs(ids.mgr, () => one(
    `insert into gates (society_id, name, kind, allowed_kinds, allows_vehicles)
     values ($1, 'Service gate', 'service', '{delivery,service,daily_help}', false) returning id`, [ids.s1]))).id;
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into gates (society_id, name) values ($1, 'My gate')`, [ids.s1]), /row-level security/));

  const ins = (name, kind, vehicle = null) => db.query(
    `insert into visits (society_id, unit_id, gate_id, visitor_name, kind, vehicle_number) values ($1, $2, $3, $4, $5, $6)`,
    [ids.s1, ids.u102, s5.service, name, kind, vehicle]);
  await as(ids.guard, async () => {
    await ins('Courier', 'delivery');
    for (const [kind, vehicle, why] of [['guest', null, /does not take guest visitors/], ['delivery', 'MH12CD3456', /does not take vehicles/]]) {
      await db.query('savepoint s');
      await assert.rejects(ins('X', kind, vehicle), why);
      await db.query('rollback to savepoint s');
    }
  });
  await commitAs(ids.mgr, () => db.query('update gates set active = false where id = $1', [s5.service]));
  await as(ids.guard, () => assert.rejects(ins('Y', 'delivery'), /Service gate is closed/));
  await commitAs(ids.mgr, () => db.query('update gates set active = true where id = $1', [s5.service]));
});

test('staff check-ins record the gate', async () => {
  const rekha = await commitAs(ids.asha, () => one(`select * from add_daily_help($1, 'Rekha', '+919900000002', 'cook')`, [ids.u101]));
  s5.rekha = rekha;
  const v = await commitAs(ids.guard, () => one(
    `select * from staff_check($1, $2, 'in', gen_random_uuid(), now(), $3)`, [ids.s1, rekha.entry_code, s5.service]));
  assert.equal(v.gate_id, s5.service);
});

test('vehicle logs: resident vehicles are recognised; unknown ones are logged too; retries are safe', async () => {
  const c = '92000000-0000-0000-0000-000000000001';
  const mine = await commitAs(ids.guard, () => one(`select * from log_vehicle($1, 'MH12AB1234', 'in', $2, now(), $3)`, [ids.s1, c, ids.gate]));
  assert.deepEqual([mine.unit_id, mine.direction, mine.gate_id], [ids.u101, 'in', ids.gate]);
  assert.equal((await commitAs(ids.guard, () => one(`select * from log_vehicle($1, 'MH12AB1234', 'in', $2)`, [ids.s1, c]))).id, mine.id);
  const stranger = await commitAs(ids.guard, () => one(`select * from log_vehicle($1, 'GJ01AB1234', 'in', gen_random_uuid())`, [ids.s1]));
  assert.equal(stranger.unit_id, null);

  await as(ids.guard, async () => {
    await db.query('savepoint s');
    await assert.rejects(db.query(`select log_vehicle($1, 'mh 12', 'in', gen_random_uuid())`, [ids.s1]), /check constraint/);
    await db.query('rollback to savepoint s');
    await assert.rejects(db.query(`select log_vehicle($1, 'MH12AB1234', 'out', gen_random_uuid(), now(), $2)`, [ids.s1, s5.service]), /does not take vehicles/);
  });
  await as(ids.asha, async () => assert.deepEqual((await rows('select number from vehicle_logs')).map((r) => r.number), ['MH12AB1234']));
  await as(ids.ravi, async () => assert.equal((await rows('select id from vehicle_logs')).length, 0));
  await as(ids.asha, () => assert.rejects(db.query(`select log_vehicle($1, 'MH12AB1234', 'in', gen_random_uuid())`, [ids.s1]), /only guards/));

  const snap = await as(ids.guard, async () => (await one('select gate_offline_snapshot($1) as s', [ids.s1])).s);
  assert.deepEqual(snap.gates.map((g) => g.name), ['Main gate', 'Service gate']);
  assert.deepEqual(snap.gates[1].allowed_kinds, ['delivery', 'service', 'daily_help']);
  assert.ok(snap.vehicles.some((v) => v.number === 'MH12AB1234' && v.unit_label === '101'));
});

test('SOS: the flat, guards and committee see it; neighbours and other societies do not', async () => {
  const a = await commitAs(ids.asha, () => one(`select * from raise_sos($1, 'medical', 'Father fell')`, [ids.u101]));
  s5.sos = a;
  assert.equal((await commitAs(ids.asha, () => one(`select id from raise_sos($1, 'medical')`, [ids.u101]))).id, a.id, 'no duplicate alarm');
  await as(ids.ravi, () => assert.rejects(db.query(`select raise_sos($1)`, [ids.u101]), /your own flat/));
  for (const [user, n] of [[ids.asha, 1], [s2ids.dev, 1], [ids.guard, 1], [ids.mgr, 1], [ids.ravi, 0], [ids.zoya, 0], [s3.guard2, 0]]) {
    await as(user, async () => assert.equal((await rows('select id from alerts where id = $1', [a.id])).length, n, `user ${user}`));
  }

  await as(ids.asha, () => assert.rejects(db.query('select acknowledge_alert($1)', [a.id]), /not found/));
  const acked = await commitAs(ids.guard, () => one('select * from acknowledge_alert($1)', [a.id]));
  assert.equal(acked.acknowledged_by, ids.guard);
  await as(ids.ravi, () => assert.rejects(db.query('select resolve_alert($1)', [a.id]), /not found/));
});

test('guards raise society-wide alarms that every member sees', async () => {
  const fire = await commitAs(ids.guard, () => one(`select * from raise_alarm($1, 'fire', 'Smoke in B wing', $2)`, [ids.s1, ids.gate]));
  s5.fire = fire;
  for (const [user, n] of [[ids.asha, 1], [ids.ravi, 1], [ids.mgr, 1], [ids.zoya, 0]]) {
    await as(user, async () => assert.equal((await rows('select id from alerts where id = $1', [fire.id])).length, n));
  }
  await as(ids.asha, () => assert.rejects(db.query(`select raise_alarm($1, 'fire')`, [ids.s1]), /only guards and the committee/));
});

test('emergency contacts: at most three, private, and texted only for that person\'s SOS', async () => {
  await commitAs(ids.asha, async () => {
    for (const n of [1, 2, 3]) {
      await db.query(`insert into emergency_contacts (full_name, phone) values ($1, $2)`, [`Contact ${n}`, `+91980000100${n}`]);
    }
  });
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into emergency_contacts (full_name, phone) values ('Four', '+919800001004')`), /at most 3/));
  await as(ids.ravi, async () => assert.equal((await rows('select id from emergency_contacts')).length, 0));

  await db.query('begin');
  try {
    await db.query('set local role service_role');
    const sos = await rows('select reason, phone from alert_notification_targets($1)', [s5.sos.id]);
    assert.equal(sos.filter((r) => r.reason === 'contact').length, 3);
    assert.ok(sos.some((r) => r.reason === 'responder'));
    assert.ok(!sos.some((r) => r.reason === 'member'), 'a flat SOS does not go to every neighbour');
    const fire = await rows('select reason from alert_notification_targets($1)', [s5.fire.id]);
    assert.ok(fire.some((r) => r.reason === 'member'));
    assert.ok(!fire.some((r) => r.reason === 'contact'));
  } finally {
    await db.query('rollback');
  }
  await as(ids.guard, () => assert.rejects(db.query('select * from alert_notification_targets($1)', [s5.sos.id]), /permission denied/));

  // Whoever raised it can call it off.
  const done = await commitAs(ids.asha, () => one('select * from resolve_alert($1)', [s5.sos.id]));
  assert.ok(done.resolved_at);
});

test('retention is set per society, within limits, and returns photo files to delete', async () => {
  await as(ids.mgr, () => assert.rejects(
    db.query('update societies set photo_retention_days = 120 where id = $1', [ids.s1]), /check constraint/));
  await commitAs(ids.mgr, () => db.query('update societies set photo_retention_days = 30 where id = $1', [ids.s1]));
  await db.query('begin');
  try {
    await db.query(`insert into visits (society_id, unit_id, visitor_name, photo_path, created_at) values
      ($1, $2, 'Forty days', 'a/forty.jpg', now() - interval '40 days'),
      ($1, $2, 'Twenty days', 'a/twenty.jpg', now() - interval '20 days'),
      ($1, $2, 'Two years', 'a/old.jpg', now() - interval '2 years'),
      ($3, $4, 'Other society', 'b/forty.jpg', now() - interval '40 days')`, [ids.s1, ids.u101, ids.s2, ids.u201]);
    await db.query('set local role service_role');
    const files = (await rows('select bucket, path from purge_expired_gate_data()')).map((r) => r.path).sort();
    assert.deepEqual(files, ['a/forty.jpg', 'a/old.jpg']);
    await db.query('reset role');
    const left = await rows(`select visitor_name, photo_path from visits where visitor_name in ('Forty days','Twenty days','Two years','Other society') order by visitor_name`);
    assert.deepEqual(left, [
      { visitor_name: 'Forty days', photo_path: null },
      { visitor_name: 'Other society', photo_path: 'b/forty.jpg' }, // society 2 keeps photos 90 days
      { visitor_name: 'Twenty days', photo_path: 'a/twenty.jpg' },
    ]);
  } finally {
    await db.query('rollback');
  }
  await as(ids.mgr, () => assert.rejects(db.query('select * from purge_expired_gate_data()'), /permission denied/));
});

test('SMS fallback picks each unanswered request once, after 30 seconds', async () => {
  await db.query('begin');
  try {
    const [old] = await rows(`insert into visits (society_id, unit_id, visitor_name, created_at) values ($1, $2, 'Waiting', now() - interval '40 seconds') returning id`, [ids.s1, ids.u101]);
    await db.query(`insert into visits (society_id, unit_id, visitor_name, created_at) values ($1, $2, 'Just now', now() - interval '5 seconds')`, [ids.s1, ids.u101]);
    await db.query(`insert into visits (society_id, unit_id, visitor_name, status, created_at) values ($1, $2, 'Answered', 'approved', now() - interval '40 seconds')`, [ids.s1, ids.u101]);
    await db.query('set local role service_role');
    const first = (await rows('select * from visits_needing_fallback() as id')).map((r) => r.id);
    assert.deepEqual(first, [old.id]);
    assert.equal((await rows('select * from visits_needing_fallback()')).length, 0);
  } finally {
    await db.query('rollback');
  }
});

// ---------------------------------------------------------------------------
// Sprint 6: billing heads, invoice runs, ledger posting
// Society: Sunrise Heights (GJ) from the sprint-1 tests. A-101 (875 sq ft,
// tenant invited, opening dues 5,000), A-102 (900 sq ft, 1,200 advance),
// Shop 1 (no carpet area). Admin: priya.
// ---------------------------------------------------------------------------
const s6 = {};
const acct = (code) => one(`select id from accounts where society_id = $1 and code = $2`, [newSociety, code]).then((r) => r.id);

test('billing heads need an account; Maharashtra caps non-occupancy at 10%', async () => {
  s6.income = await acct('4100');
  s6.sinking = await acct('3100');
  await commitAs(s1ids.priya, () => db.query(`
    insert into billing_heads (society_id, name, method, rate_paise, income_account_id, sort_order) values
      ($1, 'Maintenance', 'per_sqft', 300, $2, 1),
      ($1, 'Sinking fund', 'fixed', 50000, $3, 2)`, [newSociety, s6.income, s6.sinking]));
  await commitAs(s1ids.priya, () => db.query(`
    insert into billing_heads (society_id, name, method, rate_paise, rate_bp, income_account_id, sort_order)
    values ($1, 'Non-occupancy', 'non_occupancy', 0, 1000, $2, 3)`, [newSociety, s6.income]));

  await as(s1ids.priya, () => assert.rejects(
    db.query(`insert into billing_heads (society_id, name, method, rate_paise) values ($1, 'X', 'fixed', 100)`, [newSociety]),
    /choose the account/));
  await as(s1ids.meera, () => assert.rejects(
    db.query(`insert into billing_heads (society_id, name, method, rate_paise, income_account_id) values ($1, 'X', 'fixed', 100, $2)`, [newSociety, s6.income]),
    /row-level security/));
  // Society 1 is in Maharashtra.
  await as(ids.mgr, () => assert.rejects(
    db.query(`insert into billing_heads (society_id, name, method, rate_paise, rate_bp, income_account_id) values ($1, 'NOC', 'non_occupancy', 0, 1500, $2)`, [ids.s1, ids.income]),
    /Maharashtra caps non-occupancy/));
  // An account from another society cannot be used.
  await as(s1ids.priya, () => assert.rejects(
    db.query(`insert into billing_heads (society_id, name, method, rate_paise, income_account_id) values ($1, 'X', 'fixed', 100, $2)`, [newSociety, ids.income]),
    /foreign key/));
});

test('the preview shows every flat\'s bill, and flags flats missing an area', async () => {
  const lines = await as(s1ids.priya, () => rows(`select unit_label, head_name, amount_paise from preview_invoice_run($1, 3, '2027-04-01')`, [newSociety]));
  const byFlat = (label) => Object.fromEntries(lines.filter((l) => l.unit_label === label).map((l) => [l.head_name, l.amount_paise && Number(l.amount_paise)]));
  // A-101: 875 x 3 = 2,625 a month; tenant, so 10% of (2,625 + 500) = 312.50 a month. Three months, rounded to the rupee.
  assert.deepEqual(byFlat('A-101'), { Maintenance: 787500, 'Sinking fund': 150000, 'Non-occupancy': 93800 });
  assert.deepEqual(byFlat('A-102'), { Maintenance: 810000, 'Sinking fund': 150000 });
  assert.deepEqual(byFlat('Shop 1'), { Maintenance: null, 'Sinking fund': 150000 });
  await as(s1ids.meera, () => assert.rejects(db.query(`select * from preview_invoice_run($1, 3, '2027-04-01')`, [newSociety]), /only the committee/));
});

test('a run is a draft until issued; residents do not see drafts; periods cannot overlap', async () => {
  const run = await commitAs(s1ids.priya, () => one(`select * from create_invoice_run($1, '2027-04-01', 3, '2027-04-15')`, [newSociety]));
  s6.run = run;
  assert.deepEqual([run.status, run.invoice_count, Number(run.total_paise)], ['draft', 3, 787500 + 150000 + 93800 + 810000 + 150000 + 150000]);
  await as(s1ids.meera, async () => assert.equal((await rows('select id from invoices where run_id = $1', [run.id])).length, 0));
  await as(s1ids.priya, () => assert.rejects(
    db.query(`select create_invoice_run($1, '2027-05-01', 1, '2027-05-15')`, [newSociety]), /already a bill for part of this period/));
  await as(s1ids.meera, () => assert.rejects(
    db.query(`select create_invoice_run($1, '2027-07-01', 1, '2027-07-15')`, [newSociety]), /only the committee/));
  await as(s1ids.priya, () => assert.rejects(
    db.query(`select create_invoice_run($1, '2027-07-15', 1, '2027-07-20')`, [newSociety]), /check constraint/)); // runs start on the 1st
});

test('issuing numbers the invoices in flat order and posts them to the ledger', async () => {
  await commitAs(s1ids.priya, () => db.query('select issue_invoice_run($1)', [s6.run.id]));
  await as(s1ids.priya, async () => {
    // Numbered in the financial year of the day they are issued (today).
    s6.fy = (await one(`select financial_year(least(current_date, '2027-04-15'::date)) as fy`)).fy;
    const invs = await rows(`select number, status from invoices where run_id = $1 order by number`, [s6.run.id]);
    assert.deepEqual(invs, [1, 2, 3].map((n) => ({ number: `INV/${s6.fy}/000${n}`, status: 'issued' })));
    // Sinking fund credited to its own fund account, not income.
    const sinking = await one(`select sum(credit_paise)::bigint as c from journal_lines where account_id = $1`, [s6.sinking]);
    assert.equal(Number(sinking.c), 450000);
    await db.query('savepoint s');
    await assert.rejects(db.query('select issue_invoice_run($1)', [s6.run.id]), /already issued/);
    await db.query('rollback to savepoint s');
    await assert.rejects(db.query('select cancel_invoice_run($1)', [s6.run.id]), /credit note/);
  });
  // Meera (A-101): opening 5,000 + 7,875 + 1,500 + 938 = 15,313.
  await as(s1ids.meera, async () => {
    assert.equal(Number((await one(`select unit_balance(id) as b from units where society_id = $1 and number = '101'`, [newSociety])).b), 1531300);
    const mine = await rows(`select number, total_paise from invoices where society_id = $1`, [newSociety]);
    assert.deepEqual(mine, [{ number: `INV/${s6.fy}/0001`, total_paise: '1031300' }]);
    assert.equal((await rows('select id from invoice_lines')).length, 3);
    await assert.rejects(db.query(`select unit_balance(id) from units where society_id = $1 and number = '102'`, [newSociety]), /not your flat/);
  });
});

test('draft runs can be cancelled and redone', async () => {
  const july = await commitAs(s1ids.priya, () => one(`select * from create_invoice_run($1, '2027-07-01', 1, '2027-07-15')`, [newSociety]));
  await commitAs(s1ids.priya, () => db.query('select cancel_invoice_run($1)', [july.id]));
  await as(s1ids.priya, async () => assert.equal((await rows('select id from invoices where run_id = $1', [july.id])).length, 0));
  const again = await commitAs(s1ids.priya, () => one(`select * from create_invoice_run($1, '2027-07-01', 1, '2027-07-15')`, [newSociety]));
  assert.equal(again.status, 'draft');
  await commitAs(s1ids.priya, () => db.query('select cancel_invoice_run($1)', [again.id]));
});

test('one-off charges are issued and posted at once; the committee sees every flat\'s dues', async () => {
  const shop = (await as(s1ids.priya, () => one(`select id from units where society_id = $1 and number = 'Shop 1'`, [newSociety]))).id;
  const inv = await commitAs(s1ids.priya, () => one(
    `select * from create_one_off_invoice($1, 'Signboard fee', 100000, '4100', current_date + 15)`, [shop]));
  assert.equal(inv.status, 'issued');
  assert.match(inv.number, /^INV\/\d{4}-\d{2}\/0004$/);
  await as(s1ids.priya, () => assert.rejects(db.query(`select create_one_off_invoice($1, 'X', 0, '4100', current_date)`, [shop]), /more than 0/));
  await as(s1ids.priya, () => assert.rejects(db.query(`select create_one_off_invoice($1, 'X', 100, '1100', current_date)`, [shop]), /income or fund account/));

  const balances = await as(s1ids.priya, () => rows(`select unit_label, balance_paise from society_balances($1)`, [newSociety]));
  assert.deepEqual(balances.map((b) => [b.unit_label, Number(b.balance_paise)]), [
    ['A-101', 1531300],
    ['A-102', -120000 + 810000 + 150000],
    ['Shop 1', 150000 + 100000],
  ]);
  await as(s1ids.meera, () => assert.rejects(db.query(`select * from society_balances($1)`, [newSociety]), /only the committee/));
});

test('invoice numbers restart each financial year (April to March)', async () => {
  const fy = await rows(`select financial_year('2028-03-31') as a, financial_year('2028-04-01') as b, financial_year('2027-12-01') as c`);
  assert.deepEqual(fy[0], { a: '2027-28', b: '2028-29', c: '2027-28' });
});

// ---------------------------------------------------------------------------
// Sprint 7: payments. Society: Sunrise Heights after the sprint-6 bills.
// A-101 owes 15,313 (5,000 opening + bill INV/…/0001 of 10,313); Meera lives there.
// ---------------------------------------------------------------------------
const s7 = {};
const asService = async (fn) => {
  await db.query('begin');
  try {
    await db.query('set local role service_role');
    const out = await fn();
    await db.query('commit');
    return out;
  } catch (err) {
    await db.query('rollback');
    throw err;
  }
};
const flat = async (n) => (await one(`select id from units where society_id = $1 and number = $2`, [newSociety, n])).id;
const balanceOf = async (unit) => Number((await as(s1ids.priya, () => one('select unit_balance($1) as b', [unit]))).b);

test('online payment needs the society\'s own merchant account; fees are shown before paying', async () => {
  s7.a101 = await flat('101');
  s7.shop = await flat('Shop 1');
  await as(s1ids.meera, () => assert.rejects(
    db.query(`select * from start_online_payment($1, 100000, 'upi')`, [s7.a101]), /not set up for this society/));

  await db.query(`insert into payment_accounts (society_id, merchant_account_id, status) values ($1, 'acc_TEST123', 'active')`, [newSociety]);
  await commitAs(s1ids.priya, () => db.query('update societies set card_fee_bp = 200 where id = $1', [newSociety]));

  const upi = await commitAs(s1ids.meera, () => one(`select * from start_online_payment($1, 1031300, 'upi')`, [s7.a101]));
  assert.deepEqual([Number(upi.fee_paise), Number(upi.total_paise), upi.merchant_account_id], [0, 1031300, 'acc_TEST123']);
  const card = await commitAs(s1ids.meera, () => one(`select * from start_online_payment($1, 1000000, 'card')`, [s7.a101]));
  assert.deepEqual([Number(card.fee_paise), Number(card.total_paise)], [20000, 1020000]); // 2% passed on
  s7.upi = upi.payment_id;
  s7.card = card.payment_id;

  for (const [user, args, why] of [
    [s1ids.priya, `'${s7.a101}', 1000, 'upi'`, /your own flat/],
    [s1ids.meera, `'${s7.a101}', 1000, 'cash'`, /choose UPI, card or net banking/],
    [s1ids.meera, `'${s7.a101}', 50, 'upi'`, /between ₹1 and ₹10,00,000/],
  ]) {
    await as(user, () => assert.rejects(db.query(`select * from start_online_payment(${args})`), why));
  }
});

test('the webhook records a payment once, with a receipt, and settles the oldest bill first', async () => {
  await asService(async () => {
    await db.query(`select attach_gateway_order($1, 'plink_1')`, [s7.upi]);
    await db.query(`select attach_gateway_order($1, 'plink_2')`, [s7.card]);
  });
  const p = await asService(() => one(`select * from record_gateway_payment('plink_1', 'pay_1', 'captured', 1031300, 0)`));
  assert.equal(p.status, 'captured');
  assert.match(p.receipt_number, /^RCP\/\d{4}-\d{2}\/0001$/);
  // A retried webhook changes nothing.
  assert.equal((await asService(() => one(`select * from record_gateway_payment('plink_1', 'pay_1', 'captured', 1031300, 0)`))).receipt_number, p.receipt_number);
  assert.equal(await balanceOf(s7.a101), 500000); // the opening 5,000 remains
  await as(s1ids.meera, async () => {
    assert.deepEqual(await rows(`select status, paid_paise from invoices where unit_id = $1`, [s7.a101]),
      [{ status: 'paid', paid_paise: '1031300' }]);
    assert.equal((await rows('select payment_id from payment_allocations')).length, 1);
  });

  // The amount charged must match what was asked (amount + the passed-on fee).
  await assert.rejects(asService(() => db.query(`select record_gateway_payment('plink_2', 'pay_2', 'captured', 1000000, 0)`)), /charged 1000000 but expected 1020000/);
  const c = await asService(() => one(`select * from record_gateway_payment('plink_2', 'pay_2', 'captured', 1020000, 20000)`));
  assert.equal(c.status, 'captured');
  assert.equal(await balanceOf(s7.a101), -500000); // 5,000 paid in advance

  await assert.rejects(asService(() => db.query(`select record_gateway_payment('nope', 'x', 'captured', 1, 0)`)), /no payment for order/);
  await as(s1ids.priya, () => assert.rejects(db.query(`select record_gateway_payment('plink_1', 'x', 'captured', 1, 0)`), /permission denied/));
});

test('a fee the society absorbs is booked as bank charges; failed payments are not posted', async () => {
  const nb = await commitAs(s1ids.meera, () => one(`select * from start_online_payment($1, 50000, 'netbanking')`, [s7.a101]));
  assert.equal(Number(nb.fee_paise), 0);
  await asService(() => db.query(`select attach_gateway_order($1, 'plink_3')`, [nb.payment_id]));
  await asService(() => db.query(`select record_gateway_payment('plink_3', 'pay_3', 'captured', 50000, 590)`));
  const lines = await rows(`
    select a.code, l.debit_paise::int as dr, l.credit_paise::int as cr
    from journal_lines l join journal_entries e on e.id = l.entry_id join accounts a on a.id = l.account_id
    where e.source_id = $1 order by a.code`, [nb.payment_id]);
  assert.deepEqual(lines, [
    { code: '1100', dr: 49410, cr: 0 },
    { code: '1200', dr: 0, cr: 50000 },
    { code: '5500', dr: 590, cr: 0 },
  ]);

  const f = await commitAs(s1ids.meera, () => one(`select * from start_online_payment($1, 70000, 'upi')`, [s7.a101]));
  await asService(() => db.query(`select attach_gateway_order($1, 'plink_4')`, [f.payment_id]));
  const failed = await asService(() => one(`select * from record_gateway_payment('plink_4', 'pay_4', 'failed', 0, 0, 'Bank declined')`));
  assert.deepEqual([failed.status, failed.receipt_number, failed.failure_reason], ['failed', null, 'Bank declined']);
  assert.equal((await rows(`select id from journal_entries where source_id = $1`, [f.payment_id])).length, 0);
});

test('the office records cheques and cash; the money settles the oldest bills', async () => {
  for (const [args, why] of [
    [`'${s7.shop}', 250000, 'cheque', '', current_date`, /cheque number or transfer reference/],
    [`'${s7.shop}', 250000, 'cash', null, current_date + 1`, /last 90 days/],
    [`'${s7.shop}', 250000, 'upi', null, current_date`, /cash, cheque or bank transfer/],
  ]) {
    await as(s1ids.priya, () => assert.rejects(db.query(`select record_offline_payment(${args})`), why));
  }
  await as(s1ids.meera, () => assert.rejects(
    db.query(`select record_offline_payment($1, 1000, 'cash', null, current_date)`, [s7.a101]), /not found in your society/));

  const chq = await commitAs(s1ids.priya, () => one(
    `select * from record_offline_payment($1, 250000, 'cheque', 'CHQ 123456', current_date - 2)`, [s7.shop]));
  assert.equal(chq.status, 'captured');
  assert.equal(chq.reference, 'CHQ 123456');
  await as(s1ids.priya, async () => {
    const invs = await rows(`select total_paise::int as t, paid_paise::int as p, status from invoices where unit_id = $1 order by due_date`, [s7.shop]);
    // The one-off charge falls due first, so it is settled first.
    assert.deepEqual(invs.map((i) => [i.t, i.p, i.status]), [[100000, 100000, 'paid'], [150000, 150000, 'paid']]);
  });
  assert.equal(await balanceOf(s7.shop), 0);
  const cash = await commitAs(s1ids.priya, () => one(`select * from record_offline_payment($1, 20000, 'cash', null, current_date)`, [s7.shop]));
  const cashLine = await one(`select a.code from journal_lines l join journal_entries e on e.id = l.entry_id join accounts a on a.id = l.account_id
                              where e.source_id = $1 and l.debit_paise > 0`, [cash.id]);
  assert.equal(cashLine.code, '1150'); // cash in hand, not the bank
});

test('an advance is used up by the next bill as soon as it is issued', async () => {
  const run = await commitAs(s1ids.priya, () => one(`select * from create_invoice_run($1, '2027-07-01', 1, '2027-07-15')`, [newSociety]));
  await commitAs(s1ids.priya, () => db.query('select issue_invoice_run($1)', [run.id]));
  await as(s1ids.meera, async () => {
    const july = await one(`select total_paise::int as t, paid_paise::int as p, status from invoices where run_id = $1`, [run.id]);
    assert.deepEqual([july.p, july.status], [july.t, 'paid']);
  });
  // Meera had paid 5,500 ahead (5,000 by card + 500 by net banking); July's bill is taken from that.
  assert.equal(await balanceOf(s7.a101), -550000 + 343800);
});

test('residents see their own payments; nobody else\'s', async () => {
  await as(s1ids.meera, async () => {
    const mine = await rows(`select method, status from payments order by created_at`);
    assert.deepEqual(mine.map((p) => p.method), ['upi', 'card', 'netbanking', 'upi']);
  });
  await as(ids.asha, async () => assert.equal((await rows('select id from payments where society_id = $1', [newSociety])).length, 0));
});

test('residents can ask whether online payment is set up; outsiders get no answer', async () => {
  assert.equal((await as(s1ids.meera, () => one('select online_payment_ready($1) as r', [newSociety]))).r, true);
  assert.equal((await as(ids.asha, () => one('select online_payment_ready($1) as r', [ids.s1]))).r, false);
  assert.equal((await as(ids.asha, () => one('select online_payment_ready($1) as r', [newSociety]))).r, false);
});

// ---------------------------------------------------------------------------
// Sprint 8: interest and late fees, defaulters, collection, reminders.
// Sunrise Heights (GJ). A-102 has never paid: bills due 15 Apr and 15 Jul 2027.
// ---------------------------------------------------------------------------
const s8 = {};
const DAY = 86400000;
const days = (a, b) => Math.round((Date.parse(a) - Date.parse(b)) / DAY);

/** Expected arrears per flat as of a date, worked out here from the bills (independent of the SQL). */
async function expectedArrears(asOf, rateBp, graceDays, lateFee) {
  const invs = await rows(`
    select i.id, unit_label(i.unit_id) as flat, i.due_date::text as due, i.paid_paise::bigint as paid,
           i.interest_charged_to::text as charged_to, i.late_fee_charged,
           (select coalesce(sum(amount_paise), 0) from invoice_lines l where l.invoice_id = i.id and l.kind = 'charge')::bigint as charges
    from invoices i where i.society_id = $1 and i.status in ('issued', 'partially_paid')`, [newSociety]);
  const out = {};
  for (const i of invs) {
    const graceEnd = new Date(Date.parse(i.due) + graceDays * DAY).toISOString().slice(0, 10);
    if (graceEnd >= asOf) continue;
    const base = Math.max(0, Number(i.charges) - Number(i.paid));
    if (base === 0) continue;
    const from = i.charged_to && i.charged_to > graceEnd ? i.charged_to : graceEnd;
    const f = (out[i.flat] ??= { interest: 0, late: 0 });
    if (asOf > from) f.interest += Math.round((base * rateBp / 10000 * days(asOf, from) / 365) / 100) * 100;
    if (!i.late_fee_charged) f.late += lateFee;
  }
  return out;
}

test('interest rules: Maharashtra 12% cap, 18% ceiling elsewhere, sensible reminders', async () => {
  await as(ids.mgr, () => assert.rejects(db.query('update societies set interest_rate_bp = 1300 where id = $1', [ids.s1]), /Maharashtra caps interest/));
  await as(s1ids.priya, () => assert.rejects(db.query('update societies set interest_rate_bp = 1900 where id = $1', [newSociety]), /above 18%/));
  await as(s1ids.priya, () => assert.rejects(
    db.query(`update societies set reminder_offsets = '{-3,90}' where id = $1`, [newSociety]), /30 days before and 60 days after/));
  await commitAs(s1ids.priya, () => db.query(
    'update societies set interest_rate_bp = 1200, interest_grace_days = 15, late_fee_paise = 10000 where id = $1', [newSociety]));
});

test('the preview adds simple interest and a late fee per overdue bill', async () => {
  const lines = await as(s1ids.priya, () => rows(`select unit_label, head_name, amount_paise from preview_invoice_run($1, 1, '2027-10-01')`, [newSociety]));
  const got = {};
  for (const l of lines.filter((l) => l.head_name === 'Interest on arrears' || l.head_name === 'Late payment charge')) {
    (got[l.unit_label] ??= { interest: 0, late: 0 })[l.head_name.startsWith('Interest') ? 'interest' : 'late'] = Number(l.amount_paise);
  }
  const want = await expectedArrears('2027-10-01', 1200, 15, 10000);
  for (const f of Object.values(want)) {
    if (!f.interest) delete f.interest;
  }
  for (const f of Object.values(got)) {
    if (!f.interest) delete f.interest;
  }
  assert.deepEqual(got, want);
  // A-102's April bill (9,600, due 15 Apr + 15 days grace) by 1 Oct: 154 days at 12% = 486.05 -> 486.
  assert.ok(got['A-102'].interest >= 48600);
  assert.equal(got['A-102'].late, 20000); // two overdue bills
});

test('issuing records what was charged, so the same days are never billed twice', async () => {
  const run = await commitAs(s1ids.priya, () => one(`select * from create_invoice_run($1, '2027-10-01', 1, '2027-10-15')`, [newSociety]));
  await as(s1ids.priya, () => assert.rejects(
    db.query(`select create_invoice_run($1, '2027-12-01', 1, '2027-12-15')`, [newSociety]), /other draft bill first/));
  await commitAs(s1ids.priya, () => db.query('select issue_invoice_run($1)', [run.id]));

  await as(s1ids.priya, async () => {
    const a102 = await one(`select id from invoices where run_id = $1 and unit_id = (select id from units where society_id = $2 and number = '102')`, [run.id, newSociety]);
    const kinds = await rows(`select kind, description, interest_to::text as to from invoice_lines where invoice_id = $1 and kind <> 'charge' order by description`, [a102.id]);
    assert.equal(kinds.filter((k) => k.kind === 'interest').length, 2);
    assert.equal(kinds.filter((k) => k.kind === 'late_fee').length, 2);
    assert.ok(kinds.find((k) => k.kind === 'interest').description.match(/^Interest on arrears, INV\/.+ \(\d+ days\)$/));
    const april = await one(`select interest_charged_to::text as c, late_fee_charged as l from invoices where society_id = $1 and number like '%/0002'`, [newSociety]);
    assert.deepEqual(april, { c: '2027-10-01', l: true });
    // Interest and late fees are credited to 4200.
    const credited = await one(`select coalesce(sum(l.credit_paise), 0)::bigint as c from journal_lines l join accounts a on a.id = l.account_id
                                where a.society_id = $1 and a.code = '4200'`, [newSociety]);
    assert.ok(Number(credited.c) > 0);
  });

  // A month later: only November's days, no second late fee for the same bills,
  // and no interest on the interest lines of the October bill.
  const want = await expectedArrears('2027-11-01', 1200, 15, 10000);
  const lines = await as(s1ids.priya, () => rows(`select unit_label, head_name, amount_paise from preview_invoice_run($1, 1, '2027-11-01')`, [newSociety]));
  const a102Interest = Number(lines.find((l) => l.unit_label === 'A-102' && l.head_name === 'Interest on arrears')?.amount_paise ?? 0);
  assert.equal(a102Interest, want['A-102'].interest);
  const a102Late = Number(lines.find((l) => l.unit_label === 'A-102' && l.head_name === 'Late payment charge')?.amount_paise ?? 0);
  assert.equal(a102Late, 10000); // only the new October bill
});

test('defaulters and collection are for the committee', async () => {
  const list = await as(s1ids.priya, () => rows(`select *, oldest_due::text as due from society_defaulters($1, '2027-11-01')`, [newSociety]));
  const a102 = list.find((d) => d.unit_label === 'A-102');
  assert.deepEqual([a102.due, a102.days_overdue, a102.overdue_bills], ['2027-04-15', 200, 3]);
  assert.equal(list[0].unit_label, 'A-102'); // longest overdue first
  await as(s1ids.meera, () => assert.rejects(db.query(`select * from society_defaulters($1)`, [newSociety]), /only the committee/));

  const runs = await as(s1ids.priya, () => rows(`select period_start::text as p, billed_paise, collected_paise from society_collection($1)`, [newSociety]));
  assert.deepEqual(runs.map((r) => r.p), ['2027-10-01', '2027-07-01', '2027-04-01']);
  assert.ok(runs.every((r) => Number(r.collected_paise) <= Number(r.billed_paise)));
});

test('reminders go once per bill and offset, only in waking hours', async () => {
  await db.query('delete from reminders');
  const n1 = await asService(async () => Number((await one(`select queue_due_reminders('2027-07-12') as n`)).n));
  assert.ok(n1 >= 1); // A-102's July bill, 3 days before it is due
  assert.equal(await asService(async () => Number((await one(`select queue_due_reminders('2027-07-12') as n`)).n)), 0);

  const today = (await one(`select (now() at time zone 'Asia/Kolkata')::date::text as d`)).d;
  const night = `${today} 03:00:00+05:30`;
  const morning = `${today} 11:00:00+05:30`;
  assert.equal((await asService(() => rows('select * from take_reminders($1)', [night]))).length, 0);
  const sent = await asService(() => rows('select * from take_reminders($1)', [morning]));
  assert.ok(sent.some((r) => r.unit_label === 'A-102' && r.reason === 'upcoming' && Number(r.due_paise) > 0 && r.society_name === 'Sunrise Heights'));
  assert.equal((await asService(() => rows('select * from take_reminders($1)', [morning]))).length, 0, 'sent once');

  // By hand: not if the flat was reminded in the last day (it just was), committee only.
  const a102 = await flat('102');
  await as(s1ids.priya, () => assert.rejects(db.query('select queue_manual_reminder($1)', [a102]), /last 24 hours/));
  await db.query('delete from reminders'); // a day later
  await commitAs(s1ids.priya, () => db.query('select queue_manual_reminder($1)', [a102]));
  await as(s1ids.priya, () => assert.rejects(db.query('select queue_manual_reminder($1)', [a102]), /last 24 hours/));
  await as(s1ids.meera, () => assert.rejects(db.query('select queue_manual_reminder($1)', [a102]), /not found in your society/));
  await as(s1ids.priya, () => assert.rejects(db.query(`select * from take_reminders()`), /permission denied/));
});

// ---------------------------------------------------------------------------
// Sprint 9: notices, read receipts, helpdesk. Society 1: 101 (Asha owner,
// Dev family), 102 (Ravi owner), a guard, a committee member (mgr).
// ---------------------------------------------------------------------------
const s9 = {};
const sees = (user, sql, params) => as(user, async () => (await rows(sql, params)).length);

test('notices reach exactly their audience: everyone, a block, or a role', async () => {
  const [a] = await rows(`insert into blocks (society_id, name) values ($1, 'A') returning id`, [ids.s1]);
  const [b] = await rows(`insert into blocks (society_id, name) values ($1, 'B') returning id`, [ids.s1]);
  await db.query('update units set block_id = $1 where id = $2', [a.id, ids.u101]);
  await db.query('update units set block_id = $1 where id = $2', [b.id, ids.u102]);
  s9.blockA = a.id;

  const add = (title, blocks, roles, extra = '') => commitAs(ids.mgr, () => one(
    `insert into notices (society_id, title, body, audience_blocks, audience_roles${extra ? ', pinned' : ''})
     values ($1, $2, 'Body', $3, $4${extra ? ', true' : ''}) returning id`, [ids.s1, title, blocks, roles]));
  s9.all = (await add('Water cut on Sunday', null, null, 'pin')).id;
  s9.blockA_notice = (await add('A-wing lift service', [a.id], null)).id;
  s9.guards = (await add('Night shift roster', null, ['guard'])).id;

  const visible = async (user) => (await as(user, () => rows('select title from notices order by title'))).map((r) => r.title);
  assert.deepEqual(await visible(ids.asha), ['A-wing lift service', 'Water cut on Sunday']);
  assert.deepEqual(await visible(s2ids.dev), ['A-wing lift service', 'Water cut on Sunday']);
  assert.deepEqual(await visible(ids.ravi), ['Water cut on Sunday']);
  assert.deepEqual(await visible(ids.guard), ['Night shift roster', 'Water cut on Sunday']);
  assert.equal((await visible(ids.mgr)).length, 3);
  assert.deepEqual(await visible(ids.zoya), []);
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into notices (society_id, title, body) values ($1, 'Mine', 'x')`, [ids.s1]), /row-level security/));
});

test('read receipts: only for notices one can see; counts for the committee', async () => {
  await commitAs(ids.asha, () => db.query('insert into notice_reads (notice_id) values ($1)', [s9.blockA_notice]));
  await as(ids.ravi, () => assert.rejects(
    db.query('insert into notice_reads (notice_id) values ($1)', [s9.blockA_notice]), /row-level security/));
  const stats = await as(ids.mgr, () => one('select audience_count, read_count from notice_stats($1) where notice_id = $2', [ids.s1, s9.blockA_notice]));
  assert.deepEqual(stats, { audience_count: 2, read_count: 1 }); // Asha and Dev live in A
  await as(ids.asha, () => assert.rejects(db.query('select * from notice_stats($1)', [ids.s1]), /only the committee/));

  await db.query('begin');
  try {
    await db.query('set local role service_role');
    assert.equal((await rows('select * from notice_targets($1)', [s9.guards])).length, 1);
  } finally {
    await db.query('rollback');
  }
  await as(ids.mgr, () => assert.rejects(db.query('select * from notice_targets($1)', [s9.all]), /permission denied/));
});

test('a new complaint always starts open, numbered, with its category\'s deadline', async () => {
  const t = await commitAs(ids.asha, () => one(`
    insert into tickets (society_id, unit_id, category, description, status, assigned_to)
    values ($1, $2, 'Lift', 'Lift stuck on 3rd floor', 'closed', $3) returning *`, [ids.s1, ids.u101, ids.asha]));
  assert.equal(t.status, 'open');
  assert.equal(t.assigned_to, null);
  assert.ok(t.category_id);
  const hours = (Date.parse(t.sla_due_at) - Date.parse(t.created_at)) / 3600000;
  assert.ok(Math.abs(hours - 4) < 0.01, `lift deadline 4h, got ${hours}`);
  const t2 = await commitAs(ids.asha, () => one(
    `insert into tickets (society_id, category, description) values ($1, 'Housekeeping', 'Lobby not cleaned') returning *`, [ids.s1]));
  assert.equal(t2.ticket_no, t.ticket_no + 1);
  s9.ticket = t.id;

  assert.equal(await sees(ids.ravi, 'select id from tickets where id = $1', [t.id]), 0);
  assert.equal(await sees(ids.mgr, 'select id from tickets where id = $1', [t.id]), 1);
  // Nobody edits a complaint directly any more, not even the committee.
  for (const user of [ids.asha, ids.mgr]) {
    await as(user, async () => assert.equal((await db.query(`update tickets set status = 'closed' where id = $1`, [t.id])).rowCount, 0));
  }
});

test('helpdesk steps: assign, start, resolve, reopen, resolve, close with a rating', async () => {
  const act = (user, action, extra = {}) => commitAs(user, () => one(
    `select * from ticket_action($1, $2, $3, $4, $5)`, [s9.ticket, action, extra.note ?? null, extra.assignee ?? null, extra.rating ?? null]));
  const refuse = (user, action, why, extra = {}) => as(user, () => assert.rejects(db.query(
    `select ticket_action($1, $2, $3, $4, $5)`, [s9.ticket, action, extra.note ?? null, extra.assignee ?? null, extra.rating ?? null]), why));

  await refuse(ids.asha, 'assign', /only the committee/, { assignee: ids.mgr });
  await refuse(ids.mgr, 'assign', /manager or committee member/, { assignee: ids.ravi });
  // A neighbour cannot touch an unassigned complaint (assigned_to is null: the NULL trap).
  await refuse(ids.ravi, 'start', /complaint not found/);
  await refuse(ids.ravi, 'resolve', /complaint not found/);
  assert.equal((await act(ids.mgr, 'assign', { assignee: ids.mgr })).status, 'assigned');
  assert.equal((await act(ids.mgr, 'start')).status, 'in_progress');
  await refuse(ids.asha, 'close', /cannot close a complaint that is in_progress/);
  assert.equal((await act(ids.mgr, 'resolve', { note: 'Reset the controller' })).status, 'resolved');

  await commitAs(ids.asha, () => db.query(`insert into ticket_comments (ticket_id, body) values ($1, 'Still jerky')`, [s9.ticket]));
  await refuse(ids.asha, 'reopen', /say what is still wrong/);
  const reopened = await act(ids.asha, 'reopen', { note: 'Lift jerks between floors' });
  assert.equal(reopened.status, 'reopened');
  assert.ok(Date.parse(reopened.sla_due_at) > Date.now() + 3.9 * 3600000, 'deadline starts again');
  await act(ids.mgr, 'resolve');
  await refuse(ids.asha, 'close', /rating must be 1 to 5/, { rating: 6 });
  const closed = await act(ids.asha, 'close', { rating: 5 });
  assert.deepEqual([closed.status, closed.rating], ['closed', 5]);

  const thread = await as(ids.asha, () => rows(`select kind, body from ticket_comments where ticket_id = $1 order by created_at`, [s9.ticket]));
  assert.deepEqual(thread.filter((c) => c.kind === 'event').map((c) => c.body.split(' ')[0]),
    ['assigned', 'work', 'resolved:', 'reopened:', 'resolved', 'confirmed']);
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into ticket_comments (ticket_id, body) values ($1, 'thanks')`, [s9.ticket]), /row-level security/));
  await as(ids.asha, () => assert.rejects(
    db.query(`insert into ticket_comments (ticket_id, body, kind) values ($1, 'fake', 'event')`, [s9.ticket]), /row-level security/));
});

test('complaint photos: the raiser uploads to their own complaint; neighbours cannot see them', async () => {
  const t = await commitAs(ids.asha, () => one(
    `insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Plumbing', 'Leak') returning id`, [ids.s1, ids.u101]));
  const r = await commitAs(ids.ravi, () => one(
    `insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Plumbing', 'Leak') returning id`, [ids.s1, ids.u102]));
  const path = `${ids.s1}/${t.id}/1.jpg`;
  await commitAs(ids.asha, async () => {
    await db.query(`insert into storage.objects (bucket_id, name) values ('ticket-photos', $1)`, [path]);
    await db.query('select attach_ticket_photos($1, $2)', [t.id, [path]]);
  });
  await as(ids.asha, async () => {
    await db.query('savepoint s');
    await assert.rejects(db.query(`insert into storage.objects (bucket_id, name) values ('ticket-photos', $1)`, [`${ids.s1}/${r.id}/1.jpg`]), /row-level security/);
    await db.query('rollback to savepoint s');
    await assert.rejects(db.query('select attach_ticket_photos($1, $2)', [t.id, [`${ids.s1}/${r.id}/1.jpg`]]), /complaint not found/);
  });
  const photos = (user) => sees(user, `select id from storage.objects where bucket_id = 'ticket-photos'`);
  assert.equal(await photos(ids.asha), 1);
  assert.equal(await photos(ids.mgr), 1);
  assert.equal(await photos(ids.ravi), 0);
});

test('overdue complaints escalate: to managers first, then to the committee; once each', async () => {
  const t1 = await commitAs(ids.asha, () => one(
    `insert into tickets (society_id, unit_id, category, description) values ($1, $2, 'Security', 'Stranger at door') returning id`, [ids.s1, ids.u101]));
  // Raised 5 hours ago with a 2-hour deadline: 3 hours late, more than the 2 hours allowed -> committee.
  await db.query(`update tickets set created_at = now() - interval '5 hours', sla_due_at = now() - interval '3 hours' where id = $1`, [t1.id]);
  await db.query('begin');
  try {
    await db.query('set local role service_role');
    const out = await rows('select * from escalate_tickets()');
    const mine = out.find((o) => o.ticket_id === t1.id);
    assert.equal(mine.level, 2);
    assert.equal(mine.category, 'Security');
    assert.ok(mine.phones.length >= 1); // the committee member
    assert.equal((await rows('select * from escalate_tickets()')).filter((o) => o.ticket_id === t1.id).length, 0, 'once');
  } finally {
    await db.query('rollback');
  }
  await as(ids.mgr, () => assert.rejects(db.query('select * from escalate_tickets()'), /permission denied/));
});
