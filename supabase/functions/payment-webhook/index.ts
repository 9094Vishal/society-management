// payment-webhook: the aggregator tells us a payment succeeded or a link
// expired (FR-BILL-06, FR-INT-01). Deploy with --no-verify-jwt: Razorpay
// does not send a Supabase login; it signs the body instead, and anything
// without a valid signature is refused.
//
// record_gateway_payment (database) is safe to call twice and refuses an
// amount that does not match what was asked for. It posts the receipt to the
// ledger and settles the flat's oldest bills.
//
// Settings: RAZORPAY_WEBHOOK_SECRET.
// NOT YET RUN end to end; the signature check and event parsing are tested
// with Node (supabase/tests/razorpay.test.mjs).
import { createClient } from 'npm:@supabase/supabase-js@2.49.4';
import { parseEvent, verifySignature } from '../_shared/razorpay.ts';
import { env, json } from '../_shared/sms.ts';

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'use POST' }, 405);
  const raw = await req.text();
  if (!(await verifySignature(raw, req.headers.get('X-Razorpay-Signature'), env('RAZORPAY_WEBHOOK_SECRET')))) {
    return json({ error: 'bad signature' }, 401);
  }
  const event = parseEvent(JSON.parse(raw));
  if (event.kind === 'ignored') return json({ ignored: event.event });

  const db = createClient(env('SUPABASE_URL'), env('SUPABASE_SERVICE_ROLE_KEY'));
  const { error } = event.kind === 'captured'
    ? await db.rpc('record_gateway_payment', {
      p_order: event.linkId,
      p_gateway_payment: event.paymentId,
      p_status: 'captured',
      p_charged_paise: event.chargedPaise,
      p_fee_paise: event.feePaise,
    })
    : await db.rpc('record_gateway_payment', {
      p_order: event.linkId,
      p_gateway_payment: null,
      p_status: 'failed',
      p_charged_paise: 0,
      p_fee_paise: 0,
      p_reason: event.reason,
    });
  if (error) {
    // 500 makes Razorpay retry; a mismatch stays in the logs for us to look at.
    console.error(`payment webhook: ${error.message}`);
    return json({ error: error.message }, 500);
  }
  return json({ ok: true });
});
