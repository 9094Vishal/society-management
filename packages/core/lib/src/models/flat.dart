import 'roles.dart';

/// Someone in a flat, or an invite waiting for them (`unit_people`).
class UnitPerson {
  const UnitPerson({
    required this.id,
    required this.isInvite,
    required this.role,
    required this.status,
    this.fullName,
    this.phone,
    this.isMe = false,
    this.canRemove = false,
  });

  factory UnitPerson.fromJson(Map<String, dynamic> j) => UnitPerson(
        id: j['id'] as String,
        isInvite: j['kind'] == 'invite',
        role: MemberRole.parse(j['role'] as String),
        status: InviteState.parse(j['status'] as String),
        fullName: j['full_name'] as String?,
        phone: j['phone'] as String?,
        isMe: j['is_me'] as bool? ?? false,
        canRemove: j['can_remove'] as bool? ?? false,
      );

  /// Membership id for members, invite id for invites.
  final String id;
  final bool isInvite;
  final MemberRole role;
  final InviteState status;
  final String? fullName;
  final String? phone;
  final bool isMe;
  final bool canRemove;
}

enum InviteState {
  /// A member who has joined.
  active,

  /// Invited; joins when they log in with that number.
  pending,

  /// Waiting for the committee (FR-RES-02).
  awaitingApproval;

  static InviteState parse(String s) => switch (s) {
        'awaiting_approval' => awaitingApproval,
        'pending' => pending,
        _ => active,
      };
}

/// Who the signed-in person may add to their flat (mirrors `can_manage_person`).
List<MemberRole> rolesICanAdd(MemberRole myRole) => switch (myRole) {
      MemberRole.owner => const [MemberRole.tenant, MemberRole.family],
      MemberRole.tenant => const [MemberRole.family],
      MemberRole.manager || MemberRole.committee || MemberRole.admin =>
        const [MemberRole.owner, MemberRole.tenant, MemberRole.family],
      _ => const [],
    };

enum VehicleKind {
  car,
  twoWheeler,
  other;

  String get dbName => this == twoWheeler ? 'two_wheeler' : name;
  static VehicleKind parse(String s) => s == 'two_wheeler' ? twoWheeler : VehicleKind.values.byName(s);
}

class Vehicle {
  const Vehicle({required this.id, required this.number, required this.kind, this.makeModel, this.colour, this.parkingSlot});

  factory Vehicle.fromJson(Map<String, dynamic> j) => Vehicle(
        id: j['id'] as String,
        number: j['number'] as String,
        kind: VehicleKind.parse(j['kind'] as String),
        makeModel: j['make_model'] as String?,
        colour: j['colour'] as String?,
        parkingSlot: j['parking_slot'] as String?,
      );

  final String id;

  /// Normalised: MH12AB1234. Use [formatVehicleNumber] to show it.
  final String number;
  final VehicleKind kind;
  final String? makeModel;
  final String? colour;
  final String? parkingSlot;
}

class Pet {
  const Pet({required this.id, required this.name, required this.species, this.breed});

  factory Pet.fromJson(Map<String, dynamic> j) =>
      Pet(id: j['id'] as String, name: j['name'] as String, species: j['species'] as String, breed: j['breed'] as String?);

  final String id;
  final String name;
  final String species;
  final String? breed;
}

class DirectoryEntry {
  const DirectoryEntry({required this.membershipId, required this.fullName, required this.unitLabel, required this.role, this.phone});

  factory DirectoryEntry.fromJson(Map<String, dynamic> j) => DirectoryEntry(
        membershipId: j['membership_id'] as String,
        fullName: j['full_name'] as String? ?? '',
        unitLabel: j['unit_label'] as String? ?? '',
        role: MemberRole.parse(j['role'] as String),
        phone: j['phone'] as String?,
      );

  final String membershipId;
  final String fullName;
  final String unitLabel;
  final MemberRole role;

  /// Null unless they chose to show it.
  final String? phone;
}

/// What a person shows in the society directory (FR-RES-03).
class DirectorySettings {
  const DirectorySettings({required this.listed, required this.showPhone});
  final bool listed;
  final bool showPhone;
}

/// Someone a resident added, waiting for the committee.
class ApprovalRequest {
  const ApprovalRequest({
    required this.id,
    required this.unitLabel,
    required this.phone,
    required this.role,
    this.fullName,
    this.invitedByName,
  });

  factory ApprovalRequest.fromJson(Map<String, dynamic> j) => ApprovalRequest(
        id: j['id'] as String,
        unitLabel: j['unit_label'] as String,
        phone: j['phone'] as String,
        role: MemberRole.parse(j['role'] as String),
        fullName: j['full_name'] as String?,
        invitedByName: j['invited_by_name'] as String?,
      );

  final String id;
  final String unitLabel;
  final String phone;
  final MemberRole role;
  final String? fullName;
  final String? invitedByName;
}

class SendInvitesResult {
  const SendInvitesResult({required this.sent, required this.failed});
  final int sent;
  final int failed;
}

final _vehiclePattern = RegExp(r'^([A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}|[0-9]{2}BH[0-9]{4}[A-Z]{1,2})$');

/// "mh 12 ab-1234" → "MH12AB1234"; null if it isn't an Indian registration
/// number. Same rule as the `vehicles.number` check in the database.
String? normalizeVehicleNumber(String raw) {
  final n = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  return _vehiclePattern.hasMatch(n) ? n : null;
}

/// "MH12AB1234" → "MH 12 AB 1234" for display.
String formatVehicleNumber(String n) {
  final bh = RegExp(r'^(\d{2})(BH)(\d{4})([A-Z]{1,2})$').firstMatch(n);
  if (bh != null) return [bh[1], bh[2], bh[3], bh[4]].join(' ');
  final m = RegExp(r'^([A-Z]{2})(\d{1,2})([A-Z]{0,3})(\d{1,4})$').firstMatch(n);
  if (m == null) return n;
  return [m[1], m[2], if (m[3]!.isNotEmpty) m[3], m[4]].join(' ');
}
