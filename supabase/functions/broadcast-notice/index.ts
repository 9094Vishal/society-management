// broadcast-notice: tells a notice's audience about it (FR-COM-01, FR-COM-04).
//
// The admin console calls this after publishing. The database decides the
// audience (notice_targets: blocks and roles). An emergency notice goes on
// the "alarm" push channel, which sounds even in Do Not Disturb and is never
// held for quiet hours, and is also sent by SMS to everyone. An ordinary
// notice is push only.
//
// IVR (a phone call) for emergencies is NOT built: no voice provider yet.
//
// Request:  POST { "notice_id": uuid }  with the committee member's JWT
// Response: { "pushed": n, "sms": n }
// Settings: FCM_SERVICE_ACCOUNT, SMS_PROVIDER, MSG91_AUTH_KEY,
//           MSG91_EMERGENCY_TEMPLATE_ID (variables society, title)
//
// NOT YET RUN (no Deno on the dev machine, no Firebase project yet).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { sendPush } from '../_shared/push.ts';
import { cors, env, json, sendSms } from '../_shared/sms.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const authorization = req.headers.get('Authorization');
  if (!authorization) return json({ error: 'log in first' }, 401);
  const { notice_id } = await req.json().catch(() => ({}));
  if (!notice_id) return json({ error: 'notice_id is required' }, 400);

  const url = env('SUPABASE_URL');
  const asUser = createClient(url, env('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: authorization } } });
  const { data: notice } = await asUser
    .from('notices')
    .select('id, society_id, title, body, is_emergency, societies(name)')
    .eq('id', notice_id)
    .maybeSingle();
  if (!notice) return json({ error: 'notice not found' }, 404);
  const { data: manager } = await asUser.rpc('is_manager', { p_society: notice.society_id });
  if (manager !== true) return json({ error: 'only the committee or manager can send notices' }, 403);

  const asService = createClient(url, env('SUPABASE_SERVICE_ROLE_KEY'));
  const { data: rows, error } = await asService.rpc('notice_targets', { p_notice: notice_id });
  if (error) return json({ error: error.message }, 500);
  const targets = (rows ?? []) as { phone: string | null; tokens: string[] }[];
  // deno-lint-ignore no-explicit-any
  const society = (notice as any).societies?.name ?? '';

  const { delivered, dead } = await sendPush(targets.flatMap((t) => t.tokens), {
    title: notice.is_emergency ? `EMERGENCY: ${notice.title}` : notice.title,
    body: String(notice.body).slice(0, 180),
    data: { type: 'notice', notice_id },
    channel: notice.is_emergency ? 'alarm' : 'general',
  });
  if (dead.length) await asService.from('push_tokens').delete().in('token', dead);

  let sms = 0;
  if (notice.is_emergency) {
    const phones = [...new Set(targets.map((t) => t.phone).filter((p): p is string => !!p))];
    for (let i = 0; i < phones.length; i += 100) {
      const batch = phones.slice(i, i + 100);
      try {
        await sendSms('MSG91_EMERGENCY_TEMPLATE_ID', batch.map((phone) => ({ phone, variables: { society, title: notice.title } })),
          () => `${society} EMERGENCY: ${notice.title}. Open Aangan for details.`);
        sms += batch.length;
      } catch (e) {
        console.error(`emergency SMS failed: ${e instanceof Error ? e.message : e}`);
      }
    }
  }
  return json({ pushed: delivered.length, sms });
});
