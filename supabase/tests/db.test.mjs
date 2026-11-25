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
    assert.equal((await rows('select id from accounts where society_id = $1', [newSociety])).length, 13);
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
    // As a resident she sees her society's flats but not the invite list.
    assert.equal((await rows('select id from units where society_id = $1', [newSociety])).length, 3);
    assert.equal((await rows('select id from member_invites')).length, 0);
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
