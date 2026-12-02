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

  testWidgets('resident SOS reaches the gate; the guard responds and resolves it', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 0);

    await tapKey(tester, 'sos');
    expect(find.text('Send an alert'), findsOneWidget);
    await tapKey(tester, 'alert-kind-medical');
    await tapKey(tester, 'send-alert');
    expect(find.text('Guards and the committee have been alerted.'), findsOneWidget);
    expect(find.text('Medical from A-101'), findsOneWidget);
    final alertId = gate.alerts.single.id;

    await switchTo(tester, 1);
    expect(find.text('Medical from A-101'), findsOneWidget);
    await tapKey(tester, 'ack-$alertId');
    expect(gate.alerts.single.acknowledgedAt, isNotNull);

    await switchTo(tester, 0);
    expect(find.text('A guard is on the way.'), findsOneWidget);

    await switchTo(tester, 1);
    await tapKey(tester, 'resolve-$alertId');
    expect(find.text('Medical from A-101'), findsNothing);
  });

  testWidgets('a guard fire alarm is shown to residents', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 1);

    await tapKey(tester, 'raise-alarm');
    expect(find.byKey(const Key('alert-kind-sos')), findsNothing); // guards raise fire/medical/security
    await tapKey(tester, 'alert-kind-fire');
    await tester.enterText(find.byType(TextField).last, 'Smoke in B wing');
    await tapKey(tester, 'send-alert');

    await switchTo(tester, 0);
    expect(find.text('Fire alarm for the whole society'), findsOneWidget);
    expect(find.textContaining('Smoke in B wing'), findsOneWidget);
    // Residents cannot call off a society-wide alarm.
    expect(find.textContaining('Cancel (false alarm)'), findsNothing);
  });

  testWidgets('the service gate refuses guests and vehicles; vehicles are logged at the main gate', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    gate.knownVehicles.add(const KnownVehicle(number: 'MH12AB1234', unitLabel: 'A-101'));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 1);
    expect(find.text('Main gate'), findsOneWidget);

    // Switch this device to the service gate.
    await tapKey(tester, 'gate-picker');
    await tester.tap(find.text('Service gate').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('current-gate')), findsOneWidget);
    expect(find.text('Service gate'), findsOneWidget);

    await tapKey(tester, 'guard-new-visitor');
    await tapKey(tester, 'flat-A-101');
    await tester.enterText(find.byKey(const Key('visitor-name')), 'Friend');
    await tapKey(tester, 'send-visit');
    expect(find.text('Service gate does not take Guest. Send them to another gate.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapKey(tester, 'guard-vehicle');
    expect(find.byKey(const Key('vehicle-refused')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Back to the main gate: a resident's car and an unknown one.
    await tapKey(tester, 'gate-picker');
    await tester.tap(find.text('Main gate').last);
    await tester.pumpAndSettle();
    await tapKey(tester, 'guard-vehicle');
    await tester.enterText(find.byKey(const Key('vehicle-number')), 'mh12ab1234');
    await tapKey(tester, 'vehicle-check');
    expect(find.text('Resident vehicle · A-101'), findsOneWidget);
    await tapKey(tester, 'vehicle-in');
    expect(find.text('MH 12 AB 1234 logged in.'), findsOneWidget);
    expect(gate.vehicleLogs.single.unitLabel, 'A-101');
    expect(gate.vehicleLogs.single.checkIn, isTrue);

    await tapKey(tester, 'guard-vehicle');
    await tester.enterText(find.byKey(const Key('vehicle-number')), 'GJ01CD5678');
    await tapKey(tester, 'vehicle-check');
    expect(find.text('Not a registered resident vehicle'), findsOneWidget);
    await tapKey(tester, 'vehicle-as-visitor');
    expect(find.text('GJ 01 CD 5678'), findsOneWidget); // carried into the visitor form
  });

  testWidgets('emergency contacts: up to three', (tester) async {
    tester.view.physicalSize = const Size(600, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 0);
    await tapKey(tester, 'my-flat');
    for (final n in [1, 2, 3]) {
      await tapKey(tester, 'add-contact');
      await tester.enterText(find.byKey(const Key('contact-name')), 'Contact $n');
      await tester.enterText(find.byKey(const Key('contact-phone')), '980000100$n');
      await tapKey(tester, 'save-contact');
    }
    expect(find.text('Contact 3'), findsOneWidget);
    expect(find.byKey(const Key('add-contact')), findsNothing);
  });
}
