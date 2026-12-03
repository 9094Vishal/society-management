import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the office records a cheque; dues and the payments list update; fees are set', (tester) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final billing = DemoBillingRepository(units: () => const [DemoBillingUnit(id: 'demo-unit', label: 'A-101', areaSqft: 850)]);
    final payments = DemoPaymentRepository(billing: billing, ready: false);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        societyRepositoryProvider.overrideWithValue(DemoSocietyRepository(memberships: const [
          Membership(id: 'm1', societyId: 'soc', societyName: 'Green Meadows', role: MemberRole.committee),
        ])),
        billingRepositoryProvider.overrideWithValue(billing),
        paymentRepositoryProvider.overrideWithValue(payments),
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
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(const Key('balance-A-101'))).data, '₹3,450');
    expect(find.textContaining('Online payment is not set up yet'), findsOneWidget);

    // A cheque needs its number.
    await tester.tap(find.byKey(const Key('record-payment')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('record-amount')), '3450');
    await tester.tap(find.byKey(const Key('save-payment')));
    await tester.pumpAndSettle();
    expect(find.text('enter the cheque number or transfer reference'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('record-reference')), 'CHQ 004512');
    await tester.tap(find.byKey(const Key('save-payment')));
    await tester.pumpAndSettle();

    expect(find.text('Receipt RCP/2026-27/0001 recorded.'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('balance-A-101'))).data, '₹0');
    expect(find.text('Cheque · CHQ 004512'), findsOneWidget);

    // Card fee: 2% -> 1.5%.
    await tester.ensureVisible(find.byKey(const Key('card-fee')));
    await tester.tap(find.byKey(const Key('card-fee')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1.5%').last);
    await tester.pumpAndSettle();
    expect((await payments.feeSettings('soc')).cardBp, 150);
  });
}
