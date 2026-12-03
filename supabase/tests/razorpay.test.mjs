// Tests the Razorpay adapter's pure functions (signature check, event
// parsing) with Node's Web Crypto, by building the TypeScript with esbuild.
import { test, before } from 'node:test';
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { build } from 'esbuild';
import { join, dirname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';

const here = dirname(fileURLToPath(import.meta.url));
let rz;

before(async () => {
  const out = join(mkdtempSync(join(tmpdir(), 'aangan-rz-')), 'razorpay.mjs');
  await build({ entryPoints: [join(here, '..', 'functions', '_shared', 'razorpay.ts')], outfile: out, format: 'esm', bundle: false });
  rz = await import(pathToFileURL(out).href);
});

const secret = 'whsec_test';
const sign = (body) => createHmac('sha256', secret).update(body).digest('hex');

const paid = {
  event: 'payment_link.paid',
  payload: {
    payment_link: { entity: { id: 'plink_ABC', status: 'paid' } },
    payment: { entity: { id: 'pay_XYZ', amount: 1020000, fee: 20060, method: 'card', status: 'captured' } },
  },
};

test('accepts a correctly signed body and refuses anything else', async () => {
  const body = JSON.stringify(paid);
  assert.equal(await rz.verifySignature(body, sign(body), secret), true);
  assert.equal(await rz.verifySignature(body + ' ', sign(body), secret), false, 'body changed');
  assert.equal(await rz.verifySignature(body, sign(body), 'other_secret'), false, 'wrong secret');
  assert.equal(await rz.verifySignature(body, null, secret), false, 'no signature');
  assert.equal(await rz.verifySignature(body, 'abc', secret), false, 'short signature');
});

test('reads a paid link as a captured payment', () => {
  assert.deepEqual(rz.parseEvent(paid), {
    kind: 'captured', linkId: 'plink_ABC', paymentId: 'pay_XYZ', chargedPaise: 1020000, feePaise: 20060, method: 'card',
  });
});

test('expired and cancelled links fail the payment; other events are ignored', () => {
  assert.deepEqual(rz.parseEvent({ event: 'payment_link.expired', payload: { payment_link: { entity: { id: 'plink_1' } } } }),
    { kind: 'failed', linkId: 'plink_1', reason: 'link expired' });
  assert.equal(rz.parseEvent({ event: 'payment_link.cancelled', payload: { payment_link: { entity: { id: 'plink_2' } } } }).kind, 'failed');
  assert.equal(rz.parseEvent({ event: 'payment.authorized', payload: {} }).kind, 'ignored');
  assert.equal(rz.parseEvent(null).kind, 'ignored');
  const notCaptured = structuredClone(paid);
  notCaptured.payload.payment.entity.status = 'authorized';
  assert.equal(rz.parseEvent(notCaptured).kind, 'ignored');
});

test('the payment page offers only the method the resident chose', () => {
  assert.deepEqual(rz.checkoutMethods('upi'), { upi: '1', card: '0', netbanking: '0', wallet: '0', emi: '0', paylater: '0' });
  assert.equal(rz.checkoutMethods('card').card, '1');
});
