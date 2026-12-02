// send-invites: sends SMS invites to people added to a society (FR-SET-04).
//
// The database does the deciding (supabase/migrations/20270201000000_unit_profiles.sql,
// invites_to_send): which invites, the 24-hour and 3-send limits, the
// message, and that the caller is the society's committee or manager. That
// logic is covered by supabase/tests. This function only delivers.
//
// Request:  POST { "society_id": uuid, "invite_ids"?: uuid[] }  with the user's JWT
// Response: { "sent": n, "failed": n }
//
// Settings: SMS_PROVIDER, MSG91_AUTH_KEY (see ../_shared/sms.ts), plus
//   INVITE_LINK               link in the SMS (app store landing page)
//   MSG91_INVITE_TEMPLATE_ID  DLT template with ##name## ##society## ##flat## ##link##
//
// NOT YET RUN (no Deno on the dev machine): deploy to a dev project with
// SMS_PROVIDER=console and check the logs first.
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { cors, env, json, sendSms } from '../_shared/sms.ts';

type Invite = { invite_id: string; phone: string; full_name: string | null; society_name: string; flat: string; message: string };

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'use POST' }, 405);
  const authorization = req.headers.get('Authorization');
  if (!authorization) return json({ error: 'log in first' }, 401);

  let body: { society_id?: string; invite_ids?: string[] };
  try {
    body = await req.json();
  } catch {
    return json({ error: 'send JSON' }, 400);
  }
  if (!body.society_id) return json({ error: 'society_id is required' }, 400);

  const url = env('SUPABASE_URL');
  const link = env('INVITE_LINK', 'https://aangan.app/get');

  // As the caller: invites_to_send checks they manage this society.
  const asUser = createClient(url, env('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: authorization } } });
  const { data, error } = await asUser.rpc('invites_to_send', {
    p_society: body.society_id,
    p_link: link,
    p_invite_ids: body.invite_ids ?? null,
  });
  if (error) return json({ error: error.message }, 403);

  const invites = (data ?? []) as Invite[];
  const byPhone = new Map(invites.map((i) => [i.phone, i]));
  const asService = createClient(url, env('SUPABASE_SERVICE_ROLE_KEY'));
  let sent = 0;
  let failed = 0;
  for (let i = 0; i < invites.length; i += 100) {
    const batch = invites.slice(i, i + 100);
    try {
      await sendSms(
        'MSG91_INVITE_TEMPLATE_ID',
        batch.map((inv) => ({
          phone: inv.phone,
          variables: { name: inv.full_name ?? 'Resident', society: inv.society_name, flat: inv.flat, link },
        })),
        (r) => byPhone.get(r.phone)?.message ?? '',
      );
      sent += batch.length;
    } catch (e) {
      failed += batch.length;
      const message = e instanceof Error ? e.message : String(e);
      console.error(`invite batch failed: ${message}`);
      for (const inv of batch) {
        await asService.rpc('record_invite_send_error', { p_invite: inv.invite_id, p_error: message });
      }
    }
  }
  return json({ sent, failed });
});
