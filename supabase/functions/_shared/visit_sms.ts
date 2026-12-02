// SMS to a flat about a visitor at the gate (used by notify-visit and jobs).
// deno-lint-ignore-file no-explicit-any
import { sendSms } from './sms.ts';

export async function smsVisit(
  asService: any,
  visitId: string,
  vars: { visitor: string; purpose: string; flat: string },
  targets?: { phone: string | null }[],
): Promise<number> {
  let list = targets;
  if (!list) {
    const { data } = await asService.rpc('visit_notification_targets', { p_visit: visitId });
    list = (data ?? []) as { phone: string | null }[];
  }
  const phones = [...new Set(list.map((t) => t.phone).filter((p): p is string => !!p))];
  if (phones.length === 0) return 0;
  try {
    await sendSms(
      'MSG91_VISIT_TEMPLATE_ID',
      phones.map((phone) => ({ phone, variables: vars })),
      () => `${vars.visitor} is at the gate for ${vars.flat}. Open Aangan to approve.`,
    );
    return phones.length;
  } catch (e) {
    console.error(`visit SMS failed: ${e instanceof Error ? e.message : e}`);
    return 0;
  }
}
