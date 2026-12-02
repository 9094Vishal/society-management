import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the committee adds a gate, sets its rules, and chooses retention', (tester) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const society = 'society-x';
    final repo = DemoSocietyRepository(memberships: const [
      Membership(id: 'm1', societyId: society, societyName: 'Green Meadows', role: MemberRole.committee),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [societyRepositoryProvider.overrideWithValue(repo)],
      child: const AanganAdminApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gates'));
    await tester.pumpAndSettle();
    expect(find.text('Main gate · Main'), findsOneWidget);

    // New gates start as pedestrian: everyone on foot, no vehicles.
    await tester.tap(find.byKey(const Key('add-gate')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('gate-name')), 'Back gate');
    await tester.tap(find.byKey(const Key('save-gate')));
    await tester.pumpAndSettle();
    var back = (await repo.gates(society)).firstWhere((g) => g.name == 'Back gate');
    expect(back.kind, 'pedestrian');
    expect(back.allowsVehicles, isFalse);
    expect(back.allowedKinds, VisitKind.values);

    // Stop guests at the back gate, then close it.
    await tester.ensureVisible(find.byKey(const Key('gate-Back gate-guest')));
    await tester.tap(find.byKey(const Key('gate-Back gate-guest')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gate-open-Back gate')));
    await tester.pumpAndSettle();
    back = (await repo.gates(society)).firstWhere((g) => g.name == 'Back gate');
    expect(back.allowedKinds, isNot(contains(VisitKind.guest)));
    expect(back.active, isFalse);

    // Retention: photos for 30 days instead of 90.
    await tester.ensureVisible(find.byKey(const Key('retention-photos')));
    await tester.tap(find.byKey(const Key('retention-photos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 days').last);
    await tester.pumpAndSettle();
    expect(await repo.retention(society), (visits: 365, photos: 30));
  });
}
