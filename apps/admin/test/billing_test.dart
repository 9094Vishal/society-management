import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the committee sets up heads, previews, drafts and issues a bill', (tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final billing = DemoBillingRepository(
      stateCode: 'MH',
      units: () => const [
        DemoBillingUnit(id: 'a101', label: 'A-101', areaSqft: 850, tenanted: true),
        DemoBillingUnit(id: 'a102', label: 'A-102'),
      ],
    );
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
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No billing heads yet'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('new-bill'))).onPressed, isNull);

    Future<void> addHead(String name, String method, String rate) async {
      await tester.tap(find.byKey(const Key('add-head')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('head-name')), name);
      await tester.tap(find.byKey(const Key('head-method')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(method).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('head-rate')), rate);
      await tester.tap(find.byKey(const Key('save-head')));
      await tester.pumpAndSettle();
    }

    await addHead('Maintenance', 'Per sq ft of carpet area', '3');
    await addHead('Sinking fund', 'Fixed per flat', '500');
    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.textContaining('₹3.00 per sq ft a month'), findsOneWidget);
    // Maharashtra: non-occupancy above 10% is refused.
    await addHead('Non-occupancy', 'Non-occupancy (% of service charges, flats with tenants)', '15');
    expect(find.textContaining('Maharashtra caps non-occupancy'), findsOneWidget);
    await addHead('Non-occupancy', 'Non-occupancy (% of service charges, flats with tenants)', '10');
    expect(find.text('Non-occupancy'), findsOneWidget);

    // New bill: preview first.
    await tester.tap(find.byKey(const Key('new-bill')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preview-bill')));
    await tester.pumpAndSettle();
    expect(find.text('Bill preview'), findsOneWidget);
    // A-101: 850 x 3 = 2,550 + 500 + 10% of 3,050 = 305 -> 3,355. A-102 has no area.
    expect(find.text('₹3,355'), findsWidgets);
    expect(find.byKey(const Key('missing-area')), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-draft')));
    await tester.pumpAndSettle();

    final run = (await billing.runs('soc')).single;
    expect(run.status, 'draft');
    await tester.tap(find.byKey(Key('issue-run-${run.periodStart.month}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Issue 2 bills totalling ₹3,855?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-issue')));
    await tester.pumpAndSettle();
    expect((await billing.runs('soc')).single.status, 'issued');
    expect(find.byKey(const Key('balance-A-101')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('balance-A-101'))).data, '₹3,355');

    // One-off charge for A-102.
    await tester.ensureVisible(find.byKey(const Key('one-off')));
    await tester.tap(find.byKey(const Key('one-off')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('oneoff-flat')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A-102').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('oneoff-description')), 'Signboard fee');
    await tester.enterText(find.byKey(const Key('oneoff-amount')), '1,000');
    await tester.tap(find.byKey(const Key('save-oneoff')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('balance-A-102'))).data, '₹1,500');
  });
}
