// Debug helper: applies migrations one by one and prints where the first one fails.
import EmbeddedPostgres from 'embedded-postgres';
import pg from 'pg';
import { readdirSync, readFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const dir = mkdtempSync(join(tmpdir(), 'aangan-dbg-'));
const port = 55100 + Math.floor(Math.random() * 300);
const server = new EmbeddedPostgres({ databaseDir: dir, user: 'postgres', password: 'postgres', port, persistent: false,
  initdbFlags: ['--encoding=UTF8', '--locale=C'], onLog: () => {}, onError: () => {} });
await server.initialise();
await server.start();
const db = new pg.Client({ host: 'localhost', port, user: 'postgres', password: 'postgres', database: 'postgres' });
await db.connect();
const test = readFileSync(join(here, 'db.test.mjs'), 'utf8');
const shim = test.slice(test.indexOf('const supabaseShim = `') + 22, test.indexOf('`;', test.indexOf('const supabaseShim')));
await db.query(shim);
for (const f of readdirSync(join(here, '..', 'migrations')).sort()) {
  const sql = readFileSync(join(here, '..', 'migrations', f), 'utf8');
  try {
    await db.query(sql);
    console.log('ok', f);
  } catch (e) {
    const pos = Number(e.position ?? 0);
    console.log('FAIL', f, e.message, 'at', pos);
    console.log(sql.slice(Math.max(0, pos - 300), pos + 50));
    break;
  }
}
await db.end();
await server.stop();
rmSync(dir, { recursive: true, force: true });
