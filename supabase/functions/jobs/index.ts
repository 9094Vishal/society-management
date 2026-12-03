// jobs: background work, called on a schedule by pg_cron (see supabase/README.md).
//
//   POST /jobs?job=fallback   every minute: SMS for visitor requests still
//                             unanswered after 30 seconds (NFR-06)
//   POST /jobs?job=retention  daily: delete expired visit records and the
//                             photo files themselves (FR-GATE-09, NFR-15)
//   POST /jobs?job=reminders  every 15 minutes: queue the day's dues reminders,
//                             send those due now (FR-BILL-08); the database
//                             holds them back outside 09:00-20:00 IST
//   POST /jobs?job=escalations every 15 minutes: complaints past their deadline
//                             go to managers, then to the committee (FR-HELP-02)
//
// Protected by the CRON_SECRET secret, sent as the x-cron-secret header.
// The decisions (which visits, what has expired) are made by database
// functions covered by supabase/tests; this only delivers and deletes files.
//
// NOT YET RUN (no Deno on the dev machine).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { sendPush } from '../_shared/push.ts';
import { env, json, sendSms } from '../_shared/sms.ts';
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

  if (job === 'reminders') {
    await db.rpc('queue_due_reminders');
    const { data, error } = await db.rpc('take_reminders');
    if (error) return json({ error: error.message }, 500);
    type R = { reason: string; society_name: string; unit_label: string; due_paise: number; due_date: string; phones: string[] | null; tokens: string[] };
    let pushed = 0;
    let sms = 0;
    for (const r of (data ?? []) as R[]) {
      const amount = `₹${Math.round(r.due_paise / 100).toLocaleString('en-IN')}`;
      const body = r.reason === 'upcoming'
        ? `${amount} due on ${r.due_date} for flat ${r.unit_label}.`
        : `${amount} is overdue for flat ${r.unit_label}. Please pay to avoid interest.`;
      const { delivered } = await sendPush(r.tokens, { title: r.society_name, body, data: { type: 'dues' }, channel: 'general' });
      pushed += delivered.length;
      // SMS only when no device got the push.
      if (delivered.length === 0 && r.phones?.length) {
        try {
          await sendSms('MSG91_DUES_TEMPLATE_ID',
            r.phones.map((phone) => ({ phone, variables: { society: r.society_name, flat: r.unit_label, amount, due: r.due_date } })),
            () => `${r.society_name}: ${body}`);
          sms += r.phones.length;
        } catch (e) {
          console.error(`dues SMS failed: ${e instanceof Error ? e.message : e}`);
        }
      }
    }
    return json({ reminders: (data ?? []).length, pushed, sms });
  }

  if (job === 'escalations') {
    const { data, error } = await db.rpc('escalate_tickets');
    if (error) return json({ error: error.message }, 500);
    type E = { ticket_no: number; category: string; unit_label: string | null; level: number; phones: string[]; tokens: string[] };
    let pushed = 0;
    for (const e of (data ?? []) as E[]) {
      const { delivered } = await sendPush(e.tokens, {
        title: `Complaint #${e.ticket_no} is overdue`,
        body: `${e.category}${e.unit_label ? `, flat ${e.unit_label}` : ''}${e.level === 2 ? ' (escalated to the committee)' : ''}`,
        data: { type: 'ticket' },
        channel: 'general',
      });
      pushed += delivered.length;
    }
    return json({ escalated: (data ?? []).length, pushed });
  }

  return json({ error: 'job must be fallback, retention, reminders or escalations' }, 400);
});
