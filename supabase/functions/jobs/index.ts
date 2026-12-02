// jobs: background work, called on a schedule by pg_cron (see supabase/README.md).
//
//   POST /jobs?job=fallback   every minute: SMS for visitor requests still
//                             unanswered after 30 seconds (NFR-06)
//   POST /jobs?job=retention  daily: delete expired visit records and the
//                             photo files themselves (FR-GATE-09, NFR-15)
//
// Protected by the CRON_SECRET secret, sent as the x-cron-secret header.
// The decisions (which visits, what has expired) are made by database
// functions covered by supabase/tests; this only delivers and deletes files.
//
// NOT YET RUN (no Deno on the dev machine).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { env, json } from '../_shared/sms.ts';
import { smsVisit } from '../_shared/visit_sms.ts';

Deno.serve(async (req) => {
  if (req.headers.get('x-cron-secret') !== env('CRON_SECRET')) return json({ error: 'forbidden' }, 403);
  const job = new URL(req.url).searchParams.get('job');
  const db = createClient(env('SUPABASE_URL'), env('SUPABASE_SERVICE_ROLE_KEY'));

  if (job === 'fallback') {
    const { data: ids, error } = await db.rpc('visits_needing_fallback');
    if (error) return json({ error: error.message }, 500);
    let sms = 0;
    for (const id of (ids ?? []) as string[]) {
      const { data: v } = await db
        .from('visits')
        .select('visitor_name, purpose, units(number, blocks(name))')
        .eq('id', id)
        .single();
      // deno-lint-ignore no-explicit-any
      const unit = (v as any)?.units;
      const flat = unit?.blocks?.name ? `${unit.blocks.name}-${unit.number}` : (unit?.number ?? '');
      sms += await smsVisit(db, id, { visitor: v?.visitor_name ?? '', purpose: v?.purpose ?? '', flat });
    }
    return json({ visits: (ids ?? []).length, sms });
  }

  if (job === 'retention') {
    const { data: files, error } = await db.rpc('purge_expired_gate_data');
    if (error) return json({ error: error.message }, 500);
    const byBucket = new Map<string, string[]>();
    for (const f of (files ?? []) as { bucket: string; path: string }[]) {
      byBucket.set(f.bucket, [...(byBucket.get(f.bucket) ?? []), f.path]);
    }
    let removed = 0;
    for (const [bucket, paths] of byBucket) {
      for (let i = 0; i < paths.length; i += 100) {
        const { data, error: removeError } = await db.storage.from(bucket).remove(paths.slice(i, i + 100));
        if (removeError) console.error(`could not remove ${bucket} files: ${removeError.message}`);
        removed += data?.length ?? 0;
      }
    }
    return json({ files: removed });
  }

  return json({ error: 'job must be fallback or retention' }, 400);
});
