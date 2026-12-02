// SMS delivery shared by Edge Functions.
//   SMS_PROVIDER=console (default): log only, for development.
//   SMS_PROVIDER=msg91: MSG91 Flow API with a DLT-registered template.
// NOT YET RUN: verify the MSG91 request against their current Flow API docs.

export type SmsRecipient = { phone: string; variables: Record<string, string> };

export const env = (name: string, fallback?: string): string => {
  const value = Deno.env.get(name) ?? fallback;
  if (value === undefined) throw new Error(`missing setting ${name}`);
  return value;
};

/**
 * Sends one templated SMS to each recipient. [templateSetting] names the
 * secret holding the MSG91 template id (e.g. MSG91_TEMPLATE_ID). [preview]
 * is what the console provider logs.
 * Throws on failure.
 */
export async function sendSms(templateSetting: string, recipients: SmsRecipient[], preview: (r: SmsRecipient) => string) {
  const provider = env('SMS_PROVIDER', 'console');
  if (provider === 'console') {
    for (const r of recipients) console.log(`[sms to ${r.phone}] ${preview(r)}`);
    return;
  }
  if (provider === 'msg91') {
    const res = await fetch('https://control.msg91.com/api/v5/flow', {
      method: 'POST',
      headers: { authkey: env('MSG91_AUTH_KEY'), 'Content-Type': 'application/json', accept: 'application/json' },
      body: JSON.stringify({
        template_id: env(templateSetting),
        short_url: '0',
        recipients: recipients.map((r) => ({ mobiles: r.phone.replace('+', ''), ...r.variables })),
      }),
    });
    if (!res.ok) throw new Error(`MSG91 ${res.status}: ${(await res.text()).slice(0, 300)}`);
    return;
  }
  throw new Error(`unknown SMS_PROVIDER ${provider}`);
}

export const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

export const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });
