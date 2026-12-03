import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('interest rules, overdue flats with reminders, and real dashboard figures', (tester) async {
    tester.view.physicalSize = const Size(1440, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final billing = DemoBillingRepository(
      stateCode: 'MH',
      units: () => const [
        DemoBillingUnit(id: 'demo-unit', label: 'A-101', areaSqft: 850),
        DemoBillingUnit(id: 'u2', label: 'A-102', areaSqft: 900),
      ],
    )..today = () => DateTime(2027, 1, 10); // the sample bill (due 15 Dec 2026) is 26 days overdue
    await billing.oneOffInvoice('u2', description: 'Repairs', amountPaise: 200000, accountCode: '4100', dueDate: DateTime(2027, 1, 5));
    await billing.saveHead('soc', const BillingHead(id: '', name: 'Maintenance', method: BillingMethod.fixed, accountId: 'acc-4100', ratePaise: 300000));
    final run = await billing.createRun('soc', periodStart: DateTime(2027, 1), months: 1, dueDate: DateTime(2027, 1, 20));
    await billing.issueRun(run.id);
    final payments = DemoPaymentRepository(billing: billing);
    payments.completeDemo((await payments.startPayment('u2', amountPaise: 300000, method: PayMethod.upi)).paymentId);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        societyRepositoryProvider.overrideWithValue(DemoSocietyRepository(memberships: const [
          Membership(id: 'm1', societyId: 'soc', societyName: 'Green Meadows', role: MemberRole.committee),
        ])),
        billingRepositoryProvider.overrideWithValue(billing),
      ],
      child: const AanganAdminApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    // Dashboard: real numbers. A-102's payment settled its older repairs bill
    // first, so only A-101 (3,450, due 15 Dec) is overdue on 10 Jan.
    expect(tester.widget<Text>(find.byKey(const Key('kpi-defaulters'))).data, '1');
    expect(tester.widget<Text>(find.byKey(const Key('kpi-outstanding'))).data, '₹3,450');
    expect(find.byKey(const Key('remind-A-102')), findsNothing);
    // January bill: 6,000 billed; A-102's 3,000 went to its older repairs bill first, then 1,000 to January.
    expect(tester.widget<Text>(find.byKey(const Key('kpi-collection'))).data, '17%');
    expect(tester.widget<Text>(find.byKey(const Key('days-A-101'))).data, '26');

    // Remind A-101; a second reminder the same day is refused.
    await tester.tap(find.byKey(const Key('remind-A-101')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reminder queued'), findsOneWidget);
    await tester.tap(find.byKey(const Key('remind-A-101')));
    await tester.pumpAndSettle();
    expect(find.textContaining('reminded in the last 24 hours'), findsOneWidget);

    // Interest: Maharashtra society, 15% is refused, 12% accepted.
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('interest-rate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15%').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Maharashtra caps interest'), findsOneWidget);
    await tester.tap(find.byKey(const Key('interest-rate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12%').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('late-fee')), '100');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final s = await billing.interestSettings('soc');
    expect([s.rateBp, s.lateFeePaise], [1200, 10000]);
  });
}
