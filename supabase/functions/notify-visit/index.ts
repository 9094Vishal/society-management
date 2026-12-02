// notify-visit: tells a flat that a visitor is waiting at the gate
// (FR-GATE-02, FR-PLAT-05, NFR-06).
//
// The guard app calls this right after logging a visit. Push goes to every
// device of everyone living in the flat. If nobody in the flat has a device
// registered, they get an SMS straight away. Otherwise the jobs function
// sends the SMS if the request is still unanswered after 30 seconds.
//
// Request:  POST { "visit_id": uuid }  with the guard's JWT
// Response: { "pushed": n, "sms": n }
//
// Settings: SMS_PROVIDER, MSG91_AUTH_KEY, MSG91_VISIT_TEMPLATE_ID (variables
// visitor, purpose, flat), FCM_SERVICE_ACCOUNT. See ../_shared.
//
// NOT YET RUN (no Deno on the dev machine, no Firebase project yet).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { sendPush } from '../_shared/push.ts';
import { cors, env, json } from '../_shared/sms.ts';
import { smsVisit } from '../_shared/visit_sms.ts';

type Target = { user_id: string; phone: string | null; tokens: string[] };

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'use POST' }, 405);
  const authorization = req.headers.get('Authorization');
  if (!authorization) return json({ error: 'log in first' }, 401);
  const { visit_id } = await req.json().catch(() => ({}));
  if (!visit_id) return json({ error: 'visit_id is required' }, 400);

  const url = env('SUPABASE_URL');
  // As the guard: RLS only shows visits at their own society's gate.
  const asUser = createClient(url, env('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: authorization } } });
  const { data: visit, error } = await asUser
    .from('visits')
    .select('id, status, visitor_name, purpose, unit_id, units(number, blocks(name))')
    .eq('id', visit_id)
    .maybeSingle();
  if (error || !visit) return json({ error: 'visit not found at your gate' }, 404);
  if (visit.status !== 'pending') return json({ pushed: 0, sms: 0 });

  // deno-lint-ignore no-explicit-any
  const unit = visit.units as any;
  const flat = unit?.blocks?.name ? `${unit.blocks.name}-${unit.number}` : (unit?.number ?? '');

  const asService = createClient(url, env('SUPABASE_SERVICE_ROLE_KEY'));
  const { data: targetRows, error: targetError } = await asService.rpc('visit_notification_targets', { p_visit: visit_id });
  if (targetError) return json({ error: targetError.message }, 500);
  const targets = (targetRows ?? []) as Target[];

  const { delivered, dead } = await sendPush(targets.flatMap((t) => t.tokens), {
    title: `${visit.visitor_name} is at the gate`,
    body: [visit.purpose, flat].filter(Boolean).join(' · '),
    data: { type: 'visit', visit_id },
    channel: 'gate',
  });
  if (dead.length) await asService.from('push_tokens').delete().in('token', dead);

  let sms = 0;
  if (delivered.length === 0) {
    // No app to notify: SMS now, and mark it so the 30-second job skips it.
    sms = await smsVisit(asService, visit_id, { visitor: visit.visitor_name, purpose: visit.purpose ?? '', flat }, targets);
    await asService.from('visits').update({ fallback_sent_at: new Date().toISOString() }).eq('id', visit_id);
  }
  return json({ pushed: delivered.length, sms });
});
