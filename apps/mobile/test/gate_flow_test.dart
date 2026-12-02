import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/guard/new_visitor_screen.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCamera implements PhotoCapture {
  int taken = 0;
  @override
  Future<List<int>?> take() async {
    taken++;
    return [0xFF, 0xD8, 0xFF]; // not a real image; the test only checks it is stored
  }
}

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
  late FakeCamera camera;

  Widget app() => ProviderScope(
        overrides: [
          demoMembershipsProvider.overrideWithValue(demoMemberships),
          gateRepositoryProvider.overrideWithValue(gate),
          photoCaptureProvider.overrideWithValue(camera),
        ],
        child: const AanganMobileApp(),
      );

  setUp(() {
    gate = DemoGateRepository();
    camera = FakeCamera();
  });

  testWidgets('guard logs a visitor, resident approves, guard lets them in and out', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 1); // guard
    expect(find.text('No visitors yet today.'), findsOneWidget);

    // New visitor: a flat must be chosen.
    await tapKey(tester, 'guard-new-visitor');
    await tester.enterText(find.byKey(const Key('visitor-name')), 'Ramesh');
    await tapKey(tester, 'send-visit');
    expect(find.text('Choose a flat'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('flat-search')), 'a1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('flat-B-201')), findsNothing); // filtered out
    await tapKey(tester, 'flat-A-101');
    await tapKey(tester, 'take-photo');
    expect(find.text('Retake'), findsOneWidget);
    await tapKey(tester, 'send-visit');

    expect(find.text('Sent to A-101. Waiting for an answer.'), findsOneWidget);
    expect(find.text('Ramesh → A-101'), findsOneWidget);
    expect(find.text('Waiting for flat'), findsOneWidget);
    expect(gate.visits.single.photoPath, isNotNull);

    // The resident sees the request on Home and approves it.
    await switchTo(tester, 0);
    expect(find.text('Ramesh is at the gate'), findsOneWidget);
    await tapKey(tester, 'approve-Ramesh');
    expect(find.text('Ramesh is at the gate'), findsNothing);
    expect(gate.visits.single.decisionChannel, 'app');

    // Back at the gate: let in, then mark exit.
    await switchTo(tester, 1);
    expect(find.text('Approved'), findsOneWidget);
    await tapKey(tester, 'let_in-Ramesh');
    expect(find.text('Inside'), findsOneWidget);
    await tapKey(tester, 'exit-Ramesh');
    expect(find.text('Left'), findsOneWidget);
    expect(gate.visits.single.status, VisitStatus.exited);
  });

  testWidgets('a request pops up while the resident has the app open; deliveries can be left at the gate', (tester) async {
    tester.view.physicalSize = const Size(480, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 0); // resident of A-101

    // The guard logs a delivery for A-101 from another device.
    await gate.logVisit(const NewVisit(
        societyId: 'demo-society', unitId: 'demo-unit', visitorName: 'Swiggy', kind: VisitKind.delivery, purpose: 'Delivery'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Swiggy is at the gate'), findsNWidgets(2)); // dialog + Home card
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byKey(const Key('leave-Swiggy'))));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(gate.visits.single.status, VisitStatus.leftAtGate);

    // Visits for other flats never reach this resident.
    await gate.logVisit(const NewVisit(
        societyId: 'demo-society', unitId: 'demo-unit-102', visitorName: 'Neighbour guest', kind: VisitKind.guest));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await tester.tap(find.text('Visitors'));
    await tester.pumpAndSettle();
    expect(find.text('Swiggy'), findsOneWidget);
    expect(find.text('Leave at gate'), findsOneWidget);
    expect(find.text('Neighbour guest'), findsNothing);
  });

  testWidgets('when the resident answers by phone, the guard records it', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await gate.logVisit(const NewVisit(
        societyId: 'demo-society', unitId: 'demo-unit-201', visitorName: 'Plumber', kind: VisitKind.service));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await logInAndChoose(tester, 1);

    await tapKey(tester, 'more-Plumber');
    await tester.tap(find.text('Approved on call'));
    await tester.pumpAndSettle();
    expect(find.text('Approved'), findsOneWidget);
    expect(gate.visits.single.decisionChannel, 'guard_call');
  });
}
