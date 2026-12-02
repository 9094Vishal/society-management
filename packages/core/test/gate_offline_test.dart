import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const society = 'demo-society';

VisitorPass pass(String code, {int? maxUses = 1, String name = 'Kavita'}) => VisitorPass(
      id: 'pass-$code',
      code: code,
      guestName: name,
      unitId: 'demo-unit',
      unitLabel: 'A-101',
      kind: VisitKind.guest,
      validFrom: DateTime.now().subtract(const Duration(hours: 1)),
      validUntil: DateTime.now().add(const Duration(hours: 5)),
      maxUses: maxUses,
    );

const sunita = Staff(
  id: 'staff-1',
  fullName: 'Sunita',
  service: 'maid',
  entryCode: '222222',
  verification: PoliceVerification.verified,
  units: ['A-101'],
);

void main() {
  late DemoGateRepository gate;
  late MemoryKeyValueStore store;

  ProviderContainer container() => ProviderContainer(overrides: [
        gateRepositoryProvider.overrideWithValue(gate),
        keyValueStoreProvider.overrideWithValue(store),
        gateSyncIntervalProvider.overrideWithValue(null),
      ]);

  Future<GateOffline> ready(ProviderContainer c) async {
    c.read(gateOfflineProvider(society));
    await pumpEventQueue();
    return c.read(gateOfflineProvider(society).notifier);
  }

  setUp(() {
    gate = DemoGateRepository()
      ..passes.add(pass('111111'))
      ..staff.add(sunita);
    store = MemoryKeyValueStore();
  });

  test('codes are checked on the device, and keep working with no network', () async {
    final c = container();
    final gateOffline = await ready(c);
    expect(c.read(gateOfflineProvider(society)).snapshot.passes, hasLength(1));

    gate.offline = true;
    expect(await gateOffline.lookup('111111'), isA<PassMatch>());
    expect(await gateOffline.lookup('222222'), isA<StaffMatch>());
    expect(await gateOffline.lookup('999999'), isA<CodeInvalid>());

    // Let the guest in while offline: queued, and the one-time code is now used up on the device.
    await gateOffline.admitPass((await gateOffline.lookup('111111') as PassMatch).pass);
    await gateOffline.staffCheck(sunita, checkIn: true);
    final s = c.read(gateOfflineProvider(society));
    expect(s.online, isFalse);
    expect(s.pending, hasLength(2));
    expect(await gateOffline.lookup('111111'), isA<CodeUsedUp>());
    expect((await gateOffline.lookup('222222') as StaffMatch).staff.inside, isTrue);
    expect(gate.visits, isEmpty);

    // Network back: everything reaches the server once, in order.
    gate.offline = false;
    await gateOffline.sync();
    expect(c.read(gateOfflineProvider(society)).pending, isEmpty);
    expect(c.read(gateOfflineProvider(society)).online, isTrue);
    expect(gate.visits.map((v) => '${v.visitorName}:${v.status.name}'), ['Kavita:inside', 'Sunita:inside']);

    // A second sync sends nothing new.
    await gateOffline.sync();
    expect(gate.visits, hasLength(2));
    c.dispose();
  });

  test('the queue survives the app being closed while offline', () async {
    gate.offline = true;
    final c1 = container();
    final first = await ready(c1);
    // Nothing downloaded yet in this test, so put the pass on the device as if downloaded earlier.
    await store.write('gate.snapshot.$society', null);
    await first.logVisit(const NewVisit(
        societyId: society, unitId: 'demo-unit', visitorName: 'Plumber', kind: VisitKind.service, photoJpeg: [1, 2, 3]));
    expect(c1.read(gateOfflineProvider(society)).pending, hasLength(1));
    c1.dispose();

    gate.offline = false;
    final c2 = container();
    await ready(c2);
    expect(c2.read(gateOfflineProvider(society)).pending, isEmpty);
    expect(gate.visits.single.visitorName, 'Plumber');
    expect(gate.visits.single.photoPath, isNotNull);
    c2.dispose();
  });

  test('a code made seconds ago is found by downloading again', () async {
    final c = container();
    final gateOffline = await ready(c);
    gate.passes.add(pass('333333', name: 'New guest'));
    expect(await gateOffline.lookup('333333', now: DateTime.now().add(const Duration(seconds: 11))), isA<PassMatch>());
    c.dispose();
  });

  test('entries the server refuses are dropped and shown, without blocking the rest', () async {
    final c = container();
    final gateOffline = await ready(c);
    final kavita = (await gateOffline.lookup('111111') as PassMatch).pass;
    gate.passes.clear(); // e.g. cancelled by the resident before the guard's device heard about it
    await gateOffline.admitPass(kavita);
    await gateOffline.staffCheck(sunita, checkIn: true);
    final s = c.read(gateOfflineProvider(society));
    expect(s.pending, isEmpty);
    expect(s.refused, ['code 111111 is not valid now']);
    expect(gate.visits.single.visitorName, 'Sunita');
    gateOffline.dismissRefused();
    expect(c.read(gateOfflineProvider(society)).refused, isEmpty);
    c.dispose();
  });

  test('guard actions retried after a lost connection are not errors', () async {
    final c = container();
    final gateOffline = await ready(c);
    final v = await gate.logVisit(const NewVisit(societyId: society, unitId: 'demo-unit', visitorName: 'Guest', kind: VisitKind.guest));
    await gate.guardAction(v.id, GuardAction.approvedByCall);
    await gate.guardAction(v.id, GuardAction.letIn);
    await gateOffline.guardAction(v.id, GuardAction.letIn); // the device did not hear back the first time
    expect(c.read(gateOfflineProvider(society)).refused, isEmpty);
    c.dispose();
  });

  test('the device follows its gate rules and logs vehicles offline with the gate', () async {
    final c = container();
    final gateOffline = await ready(c);
    expect(c.read(gateOfflineProvider(society)).gate?.name, 'Main gate'); // first open gate chosen

    await gateOffline.selectGate('gate-service');
    expect(gateOffline.refusal(VisitKind.guest), GateRefusal.kind);
    expect(gateOffline.refusal(VisitKind.delivery), isNull);
    expect(gateOffline.refusal(null, vehicle: true), GateRefusal.vehicles);

    await gateOffline.selectGate('gate-main');
    gate.knownVehicles.add(const KnownVehicle(number: 'MH12AB1234', unitLabel: 'A-101'));
    await gateOffline.refreshSnapshot();
    gate.offline = true;
    expect(gateOffline.knownVehicle('MH12AB1234')?.unitLabel, 'A-101');
    await gateOffline.logVehicle('MH12AB1234', checkIn: true);
    expect(gate.vehicleLogs, isEmpty);
    gate.offline = false;
    await gateOffline.sync();
    expect(gate.vehicleLogs.single.unitLabel, 'A-101');

    // The chosen gate is remembered by the device.
    c.dispose();
    final c2 = container();
    await ready(c2);
    expect(c2.read(gateOfflineProvider(society)).gateId, 'gate-main');
    c2.dispose();
  });
}
