// create-payment: a resident starts paying their dues (FR-BILL-04, FR-BILL-07).
//
// start_online_payment (database) checks the flat, the amount and the
// society's merchant account, works out the fee and records a pending
// payment. This function asks the aggregator for a payment link on the
// society's own account and returns its URL for the app to open.
//
// Request:  POST { "unit_id": uuid, "amount_paise": int, "method": "upi"|"card"|"netbanking" }  with the user's JWT
// Response: { "payment_id": uuid, "url": string, "total_paise": int, "fee_paise": int }
//
// Settings: RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET (partner keys),
//           PAYMENT_RETURN_URL (page shown after paying; the app watches the payment itself)
//
// NOT YET RUN (no Deno on the dev machine, no sandbox keys yet).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { createPaymentLink } from '../_shared/razorpay.ts';
import { cors, env, json } from '../_shared/sms.ts';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return json({ error: 'use POST' }, 405);
  const authorization = req.headers.get('Authorization');
  if (!authorization) return json({ error: 'log in first' }, 401);
  const { unit_id, amount_paise, method } = await req.json().catch(() => ({}));
  if (!unit_id || !amount_paise || !method) return json({ error: 'unit_id, amount_paise and method are required' }, 400);

  const url = env('SUPABASE_URL');
  const asUser = createClient(url, env('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: authorization } } });
  const { data, error } = await asUser.rpc('start_online_payment', {
    p_unit: unit_id,
    p_amount_paise: amount_paise,
    p_method: method,
  });
  if (error) return json({ error: error.message }, 400);
  const start = (data as { payment_id: string; fee_paise: number; total_paise: number; provider: string; merchant_account_id: string }[])[0];
  if (start.provider !== 'razorpay') return json({ error: `provider ${start.provider} is not connected yet` }, 501);

  const { data: user } = await asUser.auth.getUser();
  const asService = createClient(url, env('SUPABASE_SERVICE_ROLE_KEY'));
  try {
    const link = await createPaymentLink({
      keyId: env('RAZORPAY_KEY_ID'),
      keySecret: env('RAZORPAY_KEY_SECRET'),
      merchantAccountId: start.merchant_account_id,
      amountPaise: start.total_paise,
      method,
      referenceId: start.payment_id,
      description: 'Society maintenance',
      callbackUrl: env('PAYMENT_RETURN_URL', 'https://aangan.app/paid'),
      phone: user?.user?.phone ? `+${user.user.phone.replace('+', '')}` : null,
    });
    await asService.rpc('attach_gateway_order', { p_payment: start.payment_id, p_order: link.id });
    return json({ payment_id: start.payment_id, url: link.url, total_paise: start.total_paise, fee_paise: start.fee_paise });
  } catch (e) {
    const message = e instanceof Error ? e.message : String(e);
    await asService.from('payments').update({ status: 'failed', failure_reason: message.slice(0, 300) }).eq('id', start.payment_id);
    return json({ error: 'could not start the payment, please try again' }, 502);
  }
});
