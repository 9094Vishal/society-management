import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/guard/guard_home.dart';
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

Future<void> logInAndChoose(WidgetTester tester, int membership) async {
  await tester.enterText(find.byKey(const Key('phone')), '9876543210');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('otp')), '123456');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tapKey(tester, 'membership-$membership');
}

Future<void> switchTo(WidgetTester tester, int membership) async {
  await tester.tap(find.byTooltip('Switch society'));
  await tester.pumpAndSettle();
  await tapKey(tester, 'membership-$membership');
}

Future<void> typeCode(WidgetTester tester, String code) async {
  for (final d in code.split('')) {
    await tester.tap(find.byKey(Key('key-$d')));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  late DemoGateRepository gate;

  Widget app() => ProviderScope(
        overrides: [
          demoMembershipsProvider.overrideWithValue(demoMemberships),
          gateRepositoryProvider.overrideWithValue(gate),
          keyValueStoreProvider.overrideWithValue(MemoryKeyValueStore()),
          gateSyncIntervalProvider.overrideWithValue(null),
        ],
        child: const AanganMobileApp(),
      );

  setUp(() => gate = DemoGateRepository());

  testWidgets('pre-approved guest, daily help and a parcel, from resident to gate', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 0); // resident of A-101

    // Pre-approve Kavita for one visit today.
    await tapKey(tester, 'open-preapprove');
    await tapKey(tester, 'create-pass');
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('guest-name')), 'Kavita');
    await tapKey(tester, 'create-pass');
    expect(find.text('Code for Kavita'), findsOneWidget);
    final code = gate.passes.single.code;
    expect(find.text(code), findsOneWidget);
    await tapKey(tester, 'pass-done');

    // Deliveries are left at the gate; add Sunita as daily help.
    await tapKey(tester, 'my-flat');
    await tapKey(tester, 'rule-leave_at_gate');
    await tapKey(tester, 'add-staff');
    await tester.enterText(find.byKey(const Key('staff-name')), 'Sunita');
    await tapKey(tester, 'save-staff');
    final staffCode = gate.staff.single.entryCode;
    expect(find.text(staffCode), findsOneWidget);
    await tapKey(tester, 'staff-done');
    expect(find.textContaining('Entry code $staffCode'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // At the gate.
    await switchTo(tester, 1);
    await tapKey(tester, 'guard-code');
    await typeCode(tester, code);
    expect(find.text('Kavita'), findsOneWidget);
    expect(find.textContaining('Guest for A-101'), findsOneWidget);
    await tapKey(tester, 'admit-pass');
    expect(find.text('Kavita let in to A-101.'), findsOneWidget);
    expect(find.text('Kavita → A-101'), findsOneWidget);
    expect(find.text('Inside'), findsOneWidget);

    // The one-time code cannot be used again; a wrong code is refused.
    await tapKey(tester, 'guard-code');
    await typeCode(tester, code);
    expect(find.byKey(const Key('code-used')), findsOneWidget);
    await tapKey(tester, 'key-clear');
    await typeCode(tester, code == '000000' ? '111111' : '000000');
    expect(find.byKey(const Key('code-invalid')), findsOneWidget);

    // Sunita checks in with her code; police verification is shown.
    await tapKey(tester, 'key-clear');
    await typeCode(tester, staffCode);
    expect(find.text('Police verification: Not submitted'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
    await tapKey(tester, 'staff-check');
    expect(find.text('Sunita checked in.'), findsOneWidget);
    expect(find.text('Sunita'), findsOneWidget);

    // A delivery for A-101 follows the household rule; the guard hands it over later.
    await tapKey(tester, 'guard-delivery');
    await tapKey(tester, 'flat-A-101');
    await tester.enterText(find.byKey(const Key('visitor-name')), 'Amazon');
    await tapKey(tester, 'send-visit');
    expect(find.text('Leave at gate'), findsOneWidget);
    await tapKey(tester, 'parcel_collected-Amazon');
    expect(find.textContaining('Collected'), findsOneWidget);
    expect(find.byKey(const Key('parcel_collected-Amazon')), findsNothing);

    // Back to the resident: the used code is gone; Sunita's attendance shows.
    await switchTo(tester, 0);
    await tester.tap(find.text('Visitors'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pass-Kavita')), findsNothing);
    expect(find.text('Kavita'), findsOneWidget);
    await tapKey(tester, 'my-flat');
    await tapKey(tester, 'staff-Sunita');
    expect(find.text('Sunita · Attendance'), findsOneWidget);
    expect(find.textContaining('In '), findsOneWidget);
  });

  testWidgets('with no network the gate still accepts codes, then syncs once', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final now = DateTime.now();
    gate.passes.add(VisitorPass(
      id: 'p1',
      code: '424242',
      guestName: 'Uncle',
      unitId: 'demo-unit',
      unitLabel: 'A-101',
      kind: VisitKind.guest,
      validFrom: now.subtract(const Duration(hours: 1)),
      validUntil: now.add(const Duration(hours: 5)),
    ));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 1); // guard; the device downloads passes on opening

    gate.offline = true;
    await tapKey(tester, 'guard-code');
    await typeCode(tester, '424242');
    expect(find.text('Uncle'), findsOneWidget);
    await tapKey(tester, 'admit-pass');
    expect(find.byKey(const Key('offline-banner')), findsOneWidget);
    expect(find.textContaining('1 entry will sync'), findsOneWidget);
    expect(gate.visits, isEmpty);

    gate.offline = false;
    final container = ProviderScope.containerOf(tester.element(find.byType(GuardHome)));
    await container.read(gateOfflineProvider('demo-society').notifier).sync();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offline-banner')), findsNothing);
    expect(gate.visits.single.visitorName, 'Uncle');
    expect(find.text('Uncle → A-101'), findsOneWidget);
  });
}
