import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('guard actions follow the same transitions as guard_visit_action', () {
    expect(GuardAction.available(VisitStatus.pending),
        [GuardAction.approvedByCall, GuardAction.deniedByCall, GuardAction.cancel]);
    expect(GuardAction.available(VisitStatus.approved), [GuardAction.letIn]);
    expect(GuardAction.available(VisitStatus.inside), [GuardAction.exit]);
    for (final done in [VisitStatus.denied, VisitStatus.leftAtGate, VisitStatus.exited, VisitStatus.expired]) {
      expect(GuardAction.available(done), isEmpty, reason: done.name);
    }
  });

  test('database names round-trip', () {
    for (final s in VisitStatus.values) {
      expect(VisitStatus.parse(s.dbName), s);
    }
    for (final k in VisitKind.values) {
      expect(VisitKind.parse(k.dbName), k);
    }
    expect(VisitStatus.leftAtGate.dbName, 'left_at_gate');
    expect(VisitKind.dailyHelp.dbName, 'daily_help');
  });

  test('visit ids are random version-4 UUIDs', () {
    final ids = {for (var i = 0; i < 1000; i++) newUuid()};
    expect(ids, hasLength(1000));
    for (final id in ids.take(20)) {
      expect(id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    }
  });

  test('demo gate refuses impossible steps, like the database', () async {
    final gate = DemoGateRepository();
    final v = await gate.logVisit(const NewVisit(societyId: 's', unitId: 'demo-unit', visitorName: 'X', kind: VisitKind.guest));
    expect(v.unitLabel, 'A-101');
    await expectLater(gate.guardAction(v.id, GuardAction.letIn), throwsA(isA<SocietyRepositoryException>()));
    await gate.decide(v.id, VisitStatus.denied);
    await expectLater(gate.decide(v.id, VisitStatus.approved), throwsA(isA<SocietyRepositoryException>()));
  });
}
