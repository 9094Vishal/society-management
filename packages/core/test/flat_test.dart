import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vehicle numbers are normalised the way the database expects', () {
    expect(normalizeVehicleNumber('mh 12 ab 1234'), 'MH12AB1234');
    expect(normalizeVehicleNumber('MH-12-AB-1234'), 'MH12AB1234');
    expect(normalizeVehicleNumber('gj1 c 5'), 'GJ1C5');
    expect(normalizeVehicleNumber('DL 3C AB 1234'), 'DL3CAB1234');
    expect(normalizeVehicleNumber('22 BH 1234 AA'), '22BH1234AA');
    for (final bad in ['', 'HELLO', '1234', 'MH12AB12345', 'M12AB1234']) {
      expect(normalizeVehicleNumber(bad), isNull, reason: bad);
    }
  });

  test('vehicle numbers display with spaces', () {
    expect(formatVehicleNumber('MH12AB1234'), 'MH 12 AB 1234');
    expect(formatVehicleNumber('GJ1C5'), 'GJ 1 C 5');
    expect(formatVehicleNumber('KA051234'), 'KA 05 1234');
    expect(formatVehicleNumber('22BH1234AA'), '22 BH 1234 AA');
  });

  test('who can add whom to a flat', () {
    expect(rolesICanAdd(MemberRole.owner), [MemberRole.tenant, MemberRole.family]);
    expect(rolesICanAdd(MemberRole.tenant), [MemberRole.family]);
    expect(rolesICanAdd(MemberRole.family), isEmpty);
    expect(rolesICanAdd(MemberRole.guard), isEmpty);
  });

  test('demo repository follows the same rules as the database', () async {
    final repo = DemoResidentRepository(requireApproval: true);
    expect(await repo.addPerson('u1', phone: '+919811100001', role: MemberRole.tenant, name: 'Tara'),
        InviteState.awaitingApproval);
    await expectLater(repo.addPerson('u1', phone: '12345', role: MemberRole.family), throwsA(isA<SocietyRepositoryException>()));
    await repo.addVehicle('s1', 'u1', number: 'MH12AB1234', kind: VehicleKind.car);
    await expectLater(
        repo.addVehicle('s1', 'u2', number: 'MH12AB1234', kind: VehicleKind.car), throwsA(isA<SocietyRepositoryException>()));
    await repo.setDirectorySettings('m1', const DirectorySettings(listed: false, showPhone: true));
    expect((await repo.directorySettings('m1')).showPhone, isFalse);
  });
}
