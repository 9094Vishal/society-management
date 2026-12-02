import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../models/flat.dart';
import '../models/gates.dart';
import '../models/passes.dart';
import '../models/visit.dart';
import 'gate_repository.dart';
import '../models/roles.dart';
import 'society_repository.dart';

/// A resident's own flat: people, vehicles, pets, and directory choices
/// (FR-RES-01/02/03). Every rule is enforced again in the database.
abstract interface class ResidentRepository {
  Future<List<UnitPerson>> people(String unitId);

  /// Returns the invite's state: pending, or awaiting the committee.
  Future<InviteState> addPerson(String unitId, {required String phone, required MemberRole role, String? name});
  Future<void> cancelInvite(String inviteId);
  Future<void> removeMember(String membershipId);

  Future<List<Vehicle>> vehicles(String unitId);
  Future<void> addVehicle(String societyId, String unitId,
      {required String number, required VehicleKind kind, String? makeModel, String? colour, String? parkingSlot});
  Future<void> deleteVehicle(String vehicleId);

  Future<List<Pet>> pets(String unitId);
  Future<void> addPet(String societyId, String unitId, {required String name, required String species, String? breed});
  Future<void> deletePet(String petId);

  Future<DirectorySettings> directorySettings(String membershipId);
  Future<void> setDirectorySettings(String membershipId, DirectorySettings settings);
  Future<List<DirectoryEntry>> directory(String societyId);

  /// Passes for the flat that are still usable (FR-GATE-01).
  Future<List<VisitorPass>> passes(String unitId);
  Future<VisitorPass> createPass(String unitId,
      {required String guestName,
      String? guestPhone,
      required VisitKind kind,
      required DateTime validFrom,
      required DateTime validUntil,
      int? maxUses});
  Future<void> revokePass(String passId);

  Future<DeliveryRule> deliveryRule(String unitId);
  Future<void> setDeliveryRule(String unitId, DeliveryRule rule);

  /// Daily help working for the flat (FR-GATE-04).
  Future<List<Staff>> dailyHelp(String unitId);
  Future<Staff> addDailyHelp(String unitId, {required String name, String? phone, required String service});
  Future<void> removeDailyHelp(String staffId, String unitId);

  /// Recent entries and exits, newest first.
  Future<List<Visit>> attendance(String staffId);

  /// People texted when this person raises an SOS (FR-GATE-07). At most 3.
  Future<List<EmergencyContact>> emergencyContacts();
  Future<void> addEmergencyContact({required String name, required String phone});
  Future<void> removeEmergencyContact(String id);
}

class SupabaseResidentRepository implements ResidentRepository {
  SupabaseResidentRepository(this._db);
  final SupabaseClient _db;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    }
  }

  @override
  Future<List<UnitPerson>> people(String unitId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('unit_people', params: {'p_unit': unitId});
        return rows.cast<Map<String, dynamic>>().map(UnitPerson.fromJson).toList();
      });

  @override
  Future<InviteState> addPerson(String unitId, {required String phone, required MemberRole role, String? name}) =>
      _guard(() async {
        final row = await _db.rpc<Map<String, dynamic>>('invite_member',
            params: {'p_unit': unitId, 'p_phone': phone, 'p_name': name, 'p_role': role.name});
        return InviteState.parse(row['status'] as String);
      });

  @override
  Future<void> cancelInvite(String inviteId) => _guard(() => _db.rpc<void>('cancel_invite', params: {'p_invite': inviteId}));

  @override
  Future<void> removeMember(String membershipId) =>
      _guard(() => _db.rpc<void>('remove_member', params: {'p_membership': membershipId}));

  @override
  Future<List<Vehicle>> vehicles(String unitId) => _guard(() async =>
      (await _db.from('vehicles').select().eq('unit_id', unitId).order('created_at')).map(Vehicle.fromJson).toList());

  @override
  Future<void> addVehicle(String societyId, String unitId,
          {required String number, required VehicleKind kind, String? makeModel, String? colour, String? parkingSlot}) =>
      _guard(() => _db.from('vehicles').insert({
            'society_id': societyId,
            'unit_id': unitId,
            'number': number,
            'kind': kind.dbName,
            'make_model': makeModel,
            'colour': colour,
            'parking_slot': parkingSlot,
          }));

  @override
  Future<void> deleteVehicle(String vehicleId) => _guard(() => _db.from('vehicles').delete().eq('id', vehicleId));

  @override
  Future<List<Pet>> pets(String unitId) => _guard(
      () async => (await _db.from('pets').select().eq('unit_id', unitId).order('created_at')).map(Pet.fromJson).toList());

  @override
  Future<void> addPet(String societyId, String unitId, {required String name, required String species, String? breed}) =>
      _guard(() => _db.from('pets').insert(
          {'society_id': societyId, 'unit_id': unitId, 'name': name, 'species': species, 'breed': breed}));

  @override
  Future<void> deletePet(String petId) => _guard(() => _db.from('pets').delete().eq('id', petId));

  @override
  Future<DirectorySettings> directorySettings(String membershipId) => _guard(() async {
        final row =
            await _db.from('memberships').select('directory_visible, show_phone').eq('id', membershipId).single();
        return DirectorySettings(listed: row['directory_visible'] as bool, showPhone: row['show_phone'] as bool);
      });

  @override
  Future<void> setDirectorySettings(String membershipId, DirectorySettings s) => _guard(() => _db.rpc<void>(
      'set_directory_visibility',
      params: {'p_membership': membershipId, 'p_listed': s.listed, 'p_show_phone': s.showPhone}));

  @override
  Future<List<DirectoryEntry>> directory(String societyId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('society_directory', params: {'p_society': societyId});
        return rows.cast<Map<String, dynamic>>().map(DirectoryEntry.fromJson).toList();
      });

  @override
  Future<List<VisitorPass>> passes(String unitId) => _guard(() async {
        final rows = await _db
            .from('visitor_passes')
            .select()
            .eq('unit_id', unitId)
            .isFilter('revoked_at', null)
            .gt('valid_until', DateTime.now().toUtc().toIso8601String())
            .order('valid_from');
        return rows.map(VisitorPass.fromJson).where((p) => !p.usedUp).toList();
      });

  @override
  Future<VisitorPass> createPass(String unitId,
          {required String guestName,
          String? guestPhone,
          required VisitKind kind,
          required DateTime validFrom,
          required DateTime validUntil,
          int? maxUses}) =>
      _guard(() async => VisitorPass.fromJson(await _db.rpc<Map<String, dynamic>>('create_pass', params: {
            'p_unit': unitId,
            'p_guest_name': guestName,
            'p_guest_phone': guestPhone,
            'p_kind': kind.dbName,
            'p_valid_from': validFrom.toUtc().toIso8601String(),
            'p_valid_until': validUntil.toUtc().toIso8601String(),
            'p_max_uses': maxUses,
          })));

  @override
  Future<void> revokePass(String passId) => _guard(() => _db.rpc<void>('revoke_pass', params: {'p_pass': passId}));

  @override
  Future<DeliveryRule> deliveryRule(String unitId) => _guard(() async =>
      DeliveryRule.parse((await _db.from('units').select('delivery_rule').eq('id', unitId).single())['delivery_rule'] as String));

  @override
  Future<void> setDeliveryRule(String unitId, DeliveryRule rule) =>
      _guard(() => _db.rpc<void>('set_delivery_rule', params: {'p_unit': unitId, 'p_rule': rule.dbName}));

  @override
  Future<List<Staff>> dailyHelp(String unitId) => _guard(() async {
        final rows = await _db.from('staff_units').select('staff(*)').eq('unit_id', unitId);
        return [for (final r in rows) Staff.fromJson(r['staff'] as Map<String, dynamic>)];
      });

  @override
  Future<Staff> addDailyHelp(String unitId, {required String name, String? phone, required String service}) =>
      _guard(() async => Staff.fromJson(await _db.rpc<Map<String, dynamic>>('add_daily_help',
          params: {'p_unit': unitId, 'p_name': name, 'p_phone': phone, 'p_service': service})));

  @override
  Future<void> removeDailyHelp(String staffId, String unitId) =>
      _guard(() => _db.rpc<void>('remove_daily_help', params: {'p_staff': staffId, 'p_unit': unitId}));

  @override
  Future<List<EmergencyContact>> emergencyContacts() => _guard(() async =>
      (await _db.from('emergency_contacts').select().order('created_at')).map(EmergencyContact.fromJson).toList());

  @override
  Future<void> addEmergencyContact({required String name, required String phone}) =>
      _guard(() => _db.from('emergency_contacts').insert({'full_name': name, 'phone': phone}));

  @override
  Future<void> removeEmergencyContact(String id) =>
      _guard(() => _db.from('emergency_contacts').delete().eq('id', id));

  @override
  Future<List<Visit>> attendance(String staffId) => _guard(() async {
        final rows =
            await _db.from('visits').select().eq('staff_id', staffId).order('created_at', ascending: false).limit(60);
        return rows.map(Visit.fromJson).toList();
      });
}

/// In-memory version for demo mode and tests. The signed-in person owns
/// every flat they ask about; that is enough to try every screen.
class DemoResidentRepository implements ResidentRepository {
  DemoResidentRepository(
      {this.myName = 'Meera Joshi', this.myPhone = '+919876543210', this.requireApproval = false, DemoGateRepository? gate})
      : gate = gate ?? DemoGateRepository();

  /// Passes, staff and delivery rules live in the demo gate, so the guard
  /// screens see what the resident sets up.
  final DemoGateRepository gate;

  final String myName;
  final String myPhone;
  bool requireApproval;

  final Map<String, List<UnitPerson>> _people = {};
  final Map<String, List<Vehicle>> _vehicles = {};
  final Map<String, List<Pet>> _pets = {};
  final Map<String, DirectorySettings> _settings = {};
  var _next = 1;

  String _id(String p) => '$p-${_next++}';

  List<UnitPerson> _flat(String unitId) => _people.putIfAbsent(unitId, () => [
        UnitPerson(
          id: 'me-$unitId',
          isInvite: false,
          role: MemberRole.owner,
          status: InviteState.active,
          fullName: myName,
          phone: myPhone,
          isMe: true,
          canRemove: true,
        ),
      ]);

  @override
  Future<List<UnitPerson>> people(String unitId) async => List.of(_flat(unitId));

  @override
  Future<InviteState> addPerson(String unitId, {required String phone, required MemberRole role, String? name}) async {
    if (!RegExp(r'^\+91[6-9]\d{9}$').hasMatch(phone)) {
      throw SocietyRepositoryException('$phone is not a valid Indian mobile number');
    }
    final people = _flat(unitId);
    final existing = people.where((p) => p.phone == phone && p.role == role).firstOrNull;
    if (existing != null) return existing.status;
    final state = requireApproval ? InviteState.awaitingApproval : InviteState.pending;
    people.add(UnitPerson(
        id: _id('invite'), isInvite: true, role: role, status: state, fullName: name, phone: phone, canRemove: true));
    return state;
  }

  @override
  Future<void> cancelInvite(String inviteId) async {
    for (final list in _people.values) {
      list.removeWhere((p) => p.isInvite && p.id == inviteId);
    }
  }

  @override
  Future<void> removeMember(String membershipId) async {
    for (final list in _people.values) {
      list.removeWhere((p) => !p.isInvite && p.id == membershipId && !p.isMe);
    }
  }

  @override
  Future<List<Vehicle>> vehicles(String unitId) async => List.of(_vehicles[unitId] ?? const []);

  @override
  Future<void> addVehicle(String societyId, String unitId,
      {required String number, required VehicleKind kind, String? makeModel, String? colour, String? parkingSlot}) async {
    if (normalizeVehicleNumber(number) != number) {
      throw SocietyRepositoryException('$number is not a valid registration number');
    }
    if (_vehicles.values.expand((v) => v).any((v) => v.number == number)) {
      throw SocietyRepositoryException('$number is already registered in this society');
    }
    _vehicles.putIfAbsent(unitId, () => []).add(Vehicle(
        id: _id('vehicle'), number: number, kind: kind, makeModel: makeModel, colour: colour, parkingSlot: parkingSlot));
    gate.knownVehicles.add(KnownVehicle(number: number, unitLabel: gate.labelOf(unitId) ?? ''));
  }

  @override
  Future<void> deleteVehicle(String vehicleId) async {
    for (final list in _vehicles.values) {
      list.removeWhere((v) => v.id == vehicleId);
    }
  }

  @override
  Future<List<Pet>> pets(String unitId) async => List.of(_pets[unitId] ?? const []);

  @override
  Future<void> addPet(String societyId, String unitId, {required String name, required String species, String? breed}) async =>
      _pets.putIfAbsent(unitId, () => []).add(Pet(id: _id('pet'), name: name, species: species, breed: breed));

  @override
  Future<void> deletePet(String petId) async {
    for (final list in _pets.values) {
      list.removeWhere((p) => p.id == petId);
    }
  }

  @override
  Future<DirectorySettings> directorySettings(String membershipId) async =>
      _settings[membershipId] ?? const DirectorySettings(listed: false, showPhone: false);

  @override
  Future<void> setDirectorySettings(String membershipId, DirectorySettings s) async =>
      _settings[membershipId] = DirectorySettings(listed: s.listed, showPhone: s.listed && s.showPhone);

  @override
  Future<List<DirectoryEntry>> directory(String societyId) async => [
        const DirectoryEntry(membershipId: 'n1', fullName: 'Asha Patil', unitLabel: 'A-102', role: MemberRole.owner),
        const DirectoryEntry(
            membershipId: 'n2', fullName: 'Ravi Shah', unitLabel: 'B-204', role: MemberRole.tenant, phone: '+919822012345'),
        for (final e in _settings.entries)
          if (e.value.listed)
            DirectoryEntry(
                membershipId: e.key,
                fullName: myName,
                unitLabel: 'A-101',
                role: MemberRole.owner,
                phone: e.value.showPhone ? myPhone : null),
      ]..sort((a, b) => a.unitLabel.compareTo(b.unitLabel));

  String _code() {
    final used = {...gate.passes.map((p) => p.code), ...gate.staff.map((s) => s.entryCode)};
    for (var i = 0;; i++) {
      final c = (newUuid().hashCode.abs() % 1000000).toString().padLeft(6, '0');
      if (!used.contains(c)) return c;
    }
  }

  @override
  Future<List<VisitorPass>> passes(String unitId) async {
    final now = DateTime.now();
    return [for (final p in gate.passes) if (p.unitId == unitId && !p.revoked && !p.usedUp && p.validUntil.isAfter(now)) p];
  }

  @override
  Future<VisitorPass> createPass(String unitId,
      {required String guestName,
      String? guestPhone,
      required VisitKind kind,
      required DateTime validFrom,
      required DateTime validUntil,
      int? maxUses}) async {
    if (guestName.trim().isEmpty) throw const SocietyRepositoryException('guest name is required');
    if (!validUntil.isAfter(validFrom) || !validUntil.isAfter(DateTime.now())) {
      throw const SocietyRepositoryException('the pass must end after it starts, and in the future');
    }
    if (validUntil.difference(validFrom) > const Duration(days: 90)) {
      throw const SocietyRepositoryException('a pass can last at most 90 days');
    }
    final pass = VisitorPass(
      id: newUuid(),
      code: _code(),
      guestName: guestName.trim(),
      guestPhone: guestPhone,
      unitId: unitId,
      unitLabel: gate.labelOf(unitId),
      kind: kind,
      validFrom: validFrom,
      validUntil: validUntil,
      maxUses: maxUses,
    );
    gate.passes.add(pass);
    gate.notify();
    return pass;
  }

  @override
  Future<void> revokePass(String passId) async {
    final i = gate.passes.indexWhere((p) => p.id == passId);
    if (i < 0) throw const SocietyRepositoryException('pass not found or already cancelled');
    final p = gate.passes[i];
    gate.passes[i] = VisitorPass(
      id: p.id,
      code: p.code,
      guestName: p.guestName,
      unitId: p.unitId,
      unitLabel: p.unitLabel,
      kind: p.kind,
      validFrom: p.validFrom,
      validUntil: p.validUntil,
      maxUses: p.maxUses,
      uses: p.uses,
      revoked: true,
    );
    gate.notify();
  }

  @override
  Future<DeliveryRule> deliveryRule(String unitId) async => gate.deliveryRules[unitId] ?? DeliveryRule.ask;

  @override
  Future<void> setDeliveryRule(String unitId, DeliveryRule rule) async => gate.deliveryRules[unitId] = rule;

  final Map<String, Set<String>> _staffUnits = {};

  @override
  Future<List<Staff>> dailyHelp(String unitId) async =>
      [for (final s in gate.staff) if (_staffUnits[s.id]?.contains(unitId) ?? false) s];

  @override
  Future<Staff> addDailyHelp(String unitId, {required String name, String? phone, required String service}) async {
    if (phone != null && !RegExp(r'^\+91[6-9]\d{9}$').hasMatch(phone)) {
      throw SocietyRepositoryException('$phone is not a valid Indian mobile number');
    }
    var staff = phone == null ? null : gate.staff.where((s) => s.phone == phone).firstOrNull;
    if (staff == null) {
      if (name.trim().isEmpty) throw const SocietyRepositoryException('name is required');
      staff = Staff(
        id: newUuid(),
        fullName: name.trim(),
        phone: phone,
        service: service,
        entryCode: _code(),
        verification: PoliceVerification.notSubmitted,
        units: [gate.labelOf(unitId) ?? ''],
      );
      gate.staff.add(staff);
    }
    _staffUnits.putIfAbsent(staff.id, () => {}).add(unitId);
    gate.notify();
    return staff;
  }

  @override
  Future<void> removeDailyHelp(String staffId, String unitId) async {
    _staffUnits[staffId]?.remove(unitId);
    if (_staffUnits[staffId]?.isEmpty ?? true) gate.staff.removeWhere((s) => s.id == staffId);
    gate.notify();
  }

  @override
  Future<List<Visit>> attendance(String staffId) async =>
      [for (final v in gate.visits.reversed) if (v.staffId == staffId) v];

  final List<EmergencyContact> _contacts = [];

  @override
  Future<List<EmergencyContact>> emergencyContacts() async => List.of(_contacts);

  @override
  Future<void> addEmergencyContact({required String name, required String phone}) async {
    if (_contacts.length >= 3) throw const SocietyRepositoryException('at most 3 emergency contacts');
    _contacts.add(EmergencyContact(id: newUuid(), fullName: name, phone: phone));
  }

  @override
  Future<void> removeEmergencyContact(String id) async => _contacts.removeWhere((c) => c.id == id);
}

final residentRepositoryProvider = Provider<ResidentRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) return SupabaseResidentRepository(Supabase.instance.client);
  final gate = ref.watch(gateRepositoryProvider);
  return DemoResidentRepository(gate: gate is DemoGateRepository ? gate : null);
});
