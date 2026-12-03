import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> openPay(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(480, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('phone')), '9876543210');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('otp')), '123456');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Dues'));
  await tester.pumpAndSettle();
  await tapKey(tester, 'pay-now');
}

/// The waiting screen shows an endless progress bar, so pumpAndSettle would
/// never finish: pump a few frames instead.
Future<void> submitPayment(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('pay-submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('pay-submit')));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.textContaining('Complete the payment on the page that opened'), findsOneWidget);
  await tester.tap(find.byKey(const Key('demo-confirm')));
  await tester.pumpAndSettle();
}

void main() {
  Widget app(DemoPaymentRepository payments) => ProviderScope(
        overrides: [
          demoMembershipsProvider.overrideWithValue([demoMemberships.first]),
          billingRepositoryProvider.overrideWithValue(payments.billing),
          paymentRepositoryProvider.overrideWithValue(payments),
        ],
        child: const AanganMobileApp(),
      );

  testWidgets('pay dues by card: fee shown first, receipt after, balance cleared', (tester) async {
    final payments = DemoPaymentRepository(); // card fee 2%
    await openPay(tester, app(payments));

    expect(find.text('Pay dues'), findsOneWidget);
    expect(find.text('Pay ₹3,450'), findsOneWidget); // UPI: no fee
    await tapKey(tester, 'method-card');
    expect(find.text('Fee ₹69.00'), findsOneWidget);
    expect(find.text('Pay ₹3,519'), findsOneWidget);
    await submitPayment(tester);
    expect(find.text('Payment received'), findsOneWidget);
    expect(find.text('Receipt RCP/2026-27/0001'), findsOneWidget);
    await tapKey(tester, 'pay-done');

    expect(find.text('Nothing due'), findsOneWidget);
    expect(find.byKey(const Key('payment-RCP/2026-27/0001')), findsOneWidget);
    expect((await payments.billing.invoices('demo-unit')).single.status, 'paid');
  });

  testWidgets('a part payment leaves the rest due', (tester) async {
    final payments = DemoPaymentRepository();
    await openPay(tester, app(payments));
    await tester.enterText(find.byKey(const Key('pay-amount')), '1000');
    await tester.pumpAndSettle();
    await submitPayment(tester);
    await tapKey(tester, 'pay-done');
    expect(find.text('₹2,450'), findsOneWidget);
    expect((await payments.billing.invoices('demo-unit')).single.status, 'partially_paid');
  });

  testWidgets('without the society\'s merchant account, residents are told to pay the office', (tester) async {
    await openPay(tester, app(DemoPaymentRepository(ready: false)));
    expect(find.byKey(const Key('online-not-ready')), findsOneWidget);
  });
}
