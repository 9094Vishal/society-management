import 'roles.dart';

/// One society + flat + role the signed-in person belongs to (FR-PLAT-04).
class Membership {
  const Membership({
    required this.id,
    required this.societyId,
    required this.societyName,
    required this.role,
    this.city,
    this.unitId,
    this.unitLabel,
  });

  factory Membership.fromJson(Map<String, dynamic> j) => Membership(
        id: j['id'] as String,
        societyId: j['society_id'] as String,
        societyName: j['society_name'] as String,
        city: j['city'] as String?,
        unitId: j['unit_id'] as String?,
        unitLabel: j['unit_label'] as String?,
        role: MemberRole.parse(j['role'] as String),
      );

  final String id;
  final String societyId;
  final String societyName;
  final String? city;
  final String? unitId;

  /// "A-101"; null for guards and committee members without a flat.
  final String? unitLabel;
  final MemberRole role;
}

/// What the admin fills in to set up a society (FR-SET-01).
class NewSociety {
  const NewSociety({
    required this.name,
    required this.stateCode,
    required this.city,
    this.legalName,
    this.registrationNumber,
    this.address,
  });

  final String name;

  /// 'MH' or 'GJ' in the pilot; picks the state rule pack.
  final String stateCode;
  final String city;
  final String? legalName;
  final String? registrationNumber;
  final String? address;
}

/// A flat as the admin console's Members page shows it.
class RosterEntry {
  const RosterEntry({
    required this.id,
    required this.number,
    this.block,
    this.floor,
    this.carpetAreaSqft,
    this.unitType,
    this.owners,
    this.tenants,
    this.pendingInvites = 0,
    this.activeMembers = 0,
    this.unsentInvites = 0,
    this.awaitingApproval = 0,
  });

  factory RosterEntry.fromJson(Map<String, dynamic> j) => RosterEntry(
        id: j['id'] as String,
        block: j['block'] as String?,
        number: j['number'] as String,
        floor: j['floor'] as int?,
        carpetAreaSqft: (j['carpet_area_sqft'] as num?)?.toDouble(),
        unitType: j['unit_type'] as String?,
        owners: j['owners'] as String?,
        tenants: j['tenants'] as String?,
        pendingInvites: (j['pending_invites'] as num?)?.toInt() ?? 0,
        activeMembers: (j['active_members'] as num?)?.toInt() ?? 0,
        unsentInvites: (j['unsent_invites'] as num?)?.toInt() ?? 0,
        awaitingApproval: (j['awaiting_approval'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String? block;
  final String number;
  final int? floor;
  final double? carpetAreaSqft;
  final String? unitType;
  final String? owners;
  final String? tenants;
  final int pendingInvites;
  final int activeMembers;

  /// Invites not yet sent by SMS.
  final int unsentInvites;
  final int awaitingApproval;

  String get label => block == null ? number : '$block-$number';
}

/// What `import_units` reports back.
class ImportSummary {
  const ImportSummary({
    required this.blocksCreated,
    required this.unitsCreated,
    required this.unitsUpdated,
    required this.invites,
    required this.openingBalancesPosted,
  });

  factory ImportSummary.fromJson(Map<String, dynamic> j) => ImportSummary(
        blocksCreated: (j['blocks_created'] as num).toInt(),
        unitsCreated: (j['units_created'] as num).toInt(),
        unitsUpdated: (j['units_updated'] as num).toInt(),
        invites: (j['invites'] as num).toInt(),
        openingBalancesPosted: (j['opening_balances_posted'] as num).toInt(),
      );

  final int blocksCreated;
  final int unitsCreated;
  final int unitsUpdated;
  final int invites;
  final int openingBalancesPosted;
}
