// Razorpay adapter: everything provider-specific lives here, so another
// aggregator (Cashfree) means replacing this file and nothing else.
//
// Uses Payment Links: the resident pays on Razorpay's own page (no card data
// in our app, PCI scope stays with Razorpay), into the society's own merchant
// account (X-Razorpay-Account, partner/sub-merchant setup), so the money
// never passes through us (FR-BILL-10).
//
// The pure functions (signature check, event parsing) are tested with Node in
// supabase/tests/razorpay.test.mjs. The HTTP call has NOT been run: verify the
// request against Razorpay's current Payment Links and Partner docs with
// sandbox keys before relying on it.

export type PaymentEvent =
  | { kind: 'captured'; linkId: string; paymentId: string; chargedPaise: number; feePaise: number; method: string }
  | { kind: 'failed'; linkId: string; reason: string }
  | { kind: 'ignored'; event: string };

const hex = (bytes: ArrayBuffer) => [...new Uint8Array(bytes)].map((b) => b.toString(16).padStart(2, '0')).join('');

/** HMAC-SHA256 of the raw body with the webhook secret, compared in constant time. */
export async function verifySignature(rawBody: string, signature: string | null, secret: string): Promise<boolean> {
  if (!signature) return false;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const expected = hex(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(rawBody)));
  if (expected.length !== signature.length) return false;
  let diff = 0;
  for (let i = 0; i < expected.length; i++) diff |= expected.charCodeAt(i) ^ signature.charCodeAt(i);
  return diff === 0;
}

/** Turns a webhook body into what the database needs. Unknown events are ignored. */
export function parseEvent(body: unknown): PaymentEvent {
  // deno-lint-ignore no-explicit-any
  const b = body as any;
  const event = String(b?.event ?? '');
  const link = b?.payload?.payment_link?.entity;
  if (event === 'payment_link.paid' && link?.id) {
    const p = b?.payload?.payment?.entity;
    if (!p?.id || p.status !== 'captured') return { kind: 'ignored', event: `${event} (payment not captured)` };
    return {
      kind: 'captured',
      linkId: String(link.id),
      paymentId: String(p.id),
      chargedPaise: Number(p.amount),
      feePaise: Number(p.fee ?? 0),
      method: String(p.method ?? ''),
    };
  }
  if ((event === 'payment_link.expired' || event === 'payment_link.cancelled') && link?.id) {
    return { kind: 'failed', linkId: String(link.id), reason: event.replace('payment_link.', 'link ') };
  }
  return { kind: 'ignored', event };
}

/** Which payment methods the link may offer, matching what the resident chose (so the fee shown is right). */
export function checkoutMethods(method: string): Record<string, string> {
  const all = { upi: '0', card: '0', netbanking: '0', wallet: '0', emi: '0', paylater: '0' };
  return { ...all, [method]: '1' };
}

export async function createPaymentLink(opts: {
  keyId: string;
  keySecret: string;
  merchantAccountId: string;
  amountPaise: number;
  method: string;
  referenceId: string;
  description: string;
  callbackUrl: string;
  phone?: string | null;
}): Promise<{ id: string; url: string }> {
  const res = await fetch('https://api.razorpay.com/v1/payment_links', {
    method: 'POST',
    headers: {
      Authorization: `Basic ${btoa(`${opts.keyId}:${opts.keySecret}`)}`,
      'Content-Type': 'application/json',
      'X-Razorpay-Account': opts.merchantAccountId,
    },
    body: JSON.stringify({
      amount: opts.amountPaise,
      currency: 'INR',
      accept_partial: false,
      reference_id: opts.referenceId,
      description: opts.description,
      customer: opts.phone ? { contact: opts.phone } : undefined,
      notify: { sms: false, email: false },
      reminder_enable: false,
      expire_by: Math.floor(Date.now() / 1000) + 30 * 60, // 30 minutes
      callback_url: opts.callbackUrl,
      callback_method: 'get',
      options: { checkout: { method: checkoutMethods(opts.method) } },
    }),
  });
  if (!res.ok) throw new Error(`Razorpay ${res.status}: ${(await res.text()).slice(0, 300)}`);
  const body = await res.json();
  return { id: body.id, url: body.short_url };
}
