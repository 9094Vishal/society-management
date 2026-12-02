// notify-alert: SOS and alarms (FR-GATE-07, FR-COM-04).
//
// Called by the app right after raise_sos / raise_alarm. Push to guards and
// the committee (and, for a society-wide alarm, to every member) on the
// "alarm" channel, which the app sets up to sound even in Do Not Disturb.
// SMS to anyone without a device, and always to the raiser's emergency
// contacts.
//
// Request:  POST { "alert_id": uuid }  with the user's JWT
// Response: { "pushed": n, "sms": n }
//
// Settings: SMS_PROVIDER, MSG91_AUTH_KEY, MSG91_ALERT_TEMPLATE_ID (variables
// kind, place, society), FCM_SERVICE_ACCOUNT. See ../_shared.
//
// NOT YET RUN (no Deno on the dev machine, no Firebase project yet).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { sendPush } from '../_shared/push.ts';
import { cors, env, json, sendSms } from '../_shared/sms.ts';

type Target = { reason: 'responder' | 'member' | 'contact'; phone: string | null; tokens: string[] };

const LABEL: Record<string, string> = { sos: 'SOS', medical: 'Medical emergency', fire: 'Fire', security: 'Security alert' };

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const authorization = req.headers.get('Authorization');
  if (!authorization) return json({ error: 'log in first' }, 401);
  const { alert_id } = await req.json().catch(() => ({}));
  if (!alert_id) return json({ error: 'alert_id is required' }, 400);

  const url = env('SUPABASE_URL');
  // As the caller: RLS only shows alerts they can see (their own SOS, or their society's alarm).
  const asUser = createClient(url, env('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: authorization } } });
  const { data: alert } = await asUser
    .from('alerts')
    .select('id, kind, note, resolved_at, societies(name), units(number, blocks(name))')
    .eq('id', alert_id)
    .maybeSingle();
  if (!alert) return json({ error: 'alert not found' }, 404);
  if (alert.resolved_at) return json({ pushed: 0, sms: 0 });

  // deno-lint-ignore no-explicit-any
  const a = alert as any;
  const place = a.units ? (a.units.blocks?.name ? `${a.units.blocks.name}-${a.units.number}` : a.units.number) : 'the gate';
  const society = a.societies?.name ?? '';
  const kind = LABEL[a.kind] ?? a.kind;

  const asService = createClient(url, env('SUPABASE_SERVICE_ROLE_KEY'));
  const { data: rows, error } = await asService.rpc('alert_notification_targets', { p_alert: alert_id });
  if (error) return json({ error: error.message }, 500);
  const targets = (rows ?? []) as Target[];

  const { delivered, dead } = await sendPush(targets.flatMap((t) => t.tokens), {
    title: `${kind}: ${place}`,
    body: [society, a.note].filter(Boolean).join(' · '),
    data: { type: 'alert', alert_id },
    channel: 'alarm',
  });
  if (dead.length) await asService.from('push_tokens').delete().in('token', dead);

  // SMS: contacts always; everyone else only if none of their devices got the push.
  const got = new Set(delivered);
  const phones = [...new Set(targets
    .filter((t) => t.reason === 'contact' || !t.tokens.some((tok) => got.has(tok)))
    .map((t) => t.phone)
    .filter((p): p is string => !!p))];
  let sms = 0;
  if (phones.length) {
    try {
      await sendSms('MSG91_ALERT_TEMPLATE_ID', phones.map((phone) => ({ phone, variables: { kind, place, society } })),
        () => `${kind} at ${place}, ${society}. Guards have been alerted.`);
      sms = phones.length;
    } catch (e) {
      console.error(`alert SMS failed: ${e instanceof Error ? e.message : e}`);
    }
  }
  return json({ pushed: delivered.length, sms });
});
