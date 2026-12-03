import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the Dues tab shows the balance and each bill with its lines', (tester) async {
    tester.view.physicalSize = const Size(480, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final billing = DemoBillingRepository();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        demoMembershipsProvider.overrideWithValue([demoMemberships.first]),
        billingRepositoryProvider.overrideWithValue(billing),
      ],
      child: const AanganMobileApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    expect(find.text('You owe'), findsOneWidget);
    await tester.tap(find.text('Dues'));
    await tester.pumpAndSettle();
    expect(find.text('₹3,450'), findsNWidgets(2)); // balance and the bill
    await tester.tap(find.text('INV/2026-27/0001'));
    await tester.pumpAndSettle();
    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('₹2,950'), findsOneWidget);
    expect(find.text('Sinking fund'), findsOneWidget);

    await tester.tap(find.byKey(const Key('pay-now')));
    await tester.pumpAndSettle();
    expect(find.text('Pay dues'), findsOneWidget); // the payment flow is covered in pay_test.dart
  });

  testWidgets('an overdue bill is flagged on the balance card', (tester) async {
    tester.view.physicalSize = const Size(480, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final billing = DemoBillingRepository();
    await billing.oneOffInvoice('demo-unit',
        description: 'Repairs', amountPaise: 50000, accountCode: '4100', dueDate: DateTime(2026, 1, 5));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        demoMembershipsProvider.overrideWithValue([demoMemberships.first]),
        billingRepositoryProvider.overrideWithValue(billing),
      ],
      child: const AanganMobileApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('overdue-since'))).data, startsWith('Overdue since'));
    expect(tester.widget<Text>(find.byKey(const Key('overdue-since'))).data, contains('2026'));
  });
}
