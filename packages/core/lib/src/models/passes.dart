import 'gates.dart';
import 'visit.dart';

/// A resident's pre-approval for a guest (FR-GATE-01).
class VisitorPass {
  const VisitorPass({
    required this.id,
    required this.code,
    required this.guestName,
    required this.kind,
    required this.validFrom,
    required this.validUntil,
    this.unitId,
    this.unitLabel,
    this.guestPhone,
    this.maxUses,
    this.uses = 0,
    this.revoked = false,
  });

  factory VisitorPass.fromJson(Map<String, dynamic> j) => VisitorPass(
        id: j['id'] as String,
        code: j['code'] as String,
        guestName: j['guest_name'] as String,
        guestPhone: j['guest_phone'] as String?,
        unitId: j['unit_id'] as String?,
        unitLabel: j['unit_label'] as String?,
        kind: VisitKind.parse(j['kind'] as String),
        validFrom: DateTime.parse(j['valid_from'] as String).toLocal(),
        validUntil: DateTime.parse(j['valid_until'] as String).toLocal(),
        maxUses: (j['max_uses'] as num?)?.toInt(),
        uses: (j['uses'] as num?)?.toInt() ?? 0,
        revoked: j['revoked_at'] != null,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'code': code,
        'guest_name': guestName,
        'guest_phone': guestPhone,
        'unit_id': unitId,
        'unit_label': unitLabel,
        'kind': kind.dbName,
        'valid_from': validFrom.toUtc().toIso8601String(),
        'valid_until': validUntil.toUtc().toIso8601String(),
        'max_uses': maxUses,
        'uses': uses,
      };

  final String id;
  final String code;
  final String guestName;
  final String? guestPhone;
  final String? unitId;
  final String? unitLabel;
  final VisitKind kind;
  final DateTime validFrom;
  final DateTime validUntil;

  /// Null = unlimited (recurring pass).
  final int? maxUses;
  final int uses;
  final bool revoked;

  bool get usedUp => maxUses != null && uses >= maxUses!;
  bool isValidAt(DateTime t) => !revoked && !usedUp && !t.isBefore(validFrom) && !t.isAfter(validUntil);

  VisitorPass withUse() => VisitorPass(
        id: id,
        code: code,
        guestName: guestName,
        guestPhone: guestPhone,
        unitId: unitId,
        unitLabel: unitLabel,
        kind: kind,
        validFrom: validFrom,
        validUntil: validUntil,
        maxUses: maxUses,
        uses: uses + 1,
        revoked: revoked,
      );
}

enum PoliceVerification {
  notSubmitted,
  submitted,
  verified,
  rejected;

  String get dbName => switch (this) {
        notSubmitted => 'not_submitted',
        _ => name,
      };
  static PoliceVerification parse(String s) => s == 'not_submitted' ? notSubmitted : PoliceVerification.values.byName(s);
}

const staffServices = ['maid', 'cook', 'driver', 'nanny', 'car_cleaner', 'other'];

/// Daily help (FR-GATE-04).
class Staff {
  const Staff({
    required this.id,
    required this.fullName,
    required this.service,
    required this.entryCode,
    required this.verification,
    this.phone,
    this.photoPath,
    this.units = const [],
    this.inside = false,
    this.active = true,
  });

  factory Staff.fromJson(Map<String, dynamic> j) => Staff(
        id: j['id'] as String,
        fullName: j['full_name'] as String,
        service: j['service'] as String,
        entryCode: (j['entry_code'] ?? j['code']) as String,
        verification: PoliceVerification.parse(j['police_verification'] as String),
        phone: j['phone'] as String?,
        photoPath: j['photo_path'] as String?,
        units: [for (final u in (j['units'] as List?) ?? const []) u as String],
        inside: j['inside'] as bool? ?? false,
        active: j['active'] as bool? ?? true,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'full_name': fullName,
        'service': service,
        'code': entryCode,
        'police_verification': verification.dbName,
        'phone': phone,
        'photo_path': photoPath,
        'units': units,
        'inside': inside,
        'active': active,
      };

  final String id;
  final String fullName;
  final String service;
  final String entryCode;
  final PoliceVerification verification;
  final String? phone;
  final String? photoPath;

  /// Flats they work for, e.g. ["A-101", "B-202"].
  final List<String> units;
  final bool inside;
  final bool active;

  Staff withInside(bool value) => Staff(
        id: id,
        fullName: fullName,
        service: service,
        entryCode: entryCode,
        verification: verification,
        phone: phone,
        photoPath: photoPath,
        units: units,
        inside: value,
        active: active,
      );
}

/// What happens to deliveries for a flat (FR-GATE-03).
enum DeliveryRule {
  ask,
  leaveAtGate,
  allowIn;

  String get dbName => switch (this) {
        ask => 'ask',
        leaveAtGate => 'leave_at_gate',
        allowIn => 'allow_in',
      };
  static DeliveryRule parse(String s) => DeliveryRule.values.firstWhere((r) => r.dbName == s);
}

/// What the guard device keeps for working offline (`gate_offline_snapshot`).
class GateSnapshot {
  const GateSnapshot({
    required this.takenAt,
    required this.passes,
    required this.staff,
    this.gates = const [],
    this.vehicles = const [],
  });

  factory GateSnapshot.fromJson(Map<String, dynamic> j) => GateSnapshot(
        takenAt: DateTime.parse(j['taken_at'] as String).toLocal(),
        passes: [for (final p in (j['passes'] as List)) VisitorPass.fromJson(p as Map<String, dynamic>)],
        staff: [for (final s in (j['staff'] as List)) Staff.fromJson(s as Map<String, dynamic>)],
        gates: [for (final g in (j['gates'] as List? ?? const [])) Gate.fromJson(g as Map<String, dynamic>)],
        vehicles: [for (final v in (j['vehicles'] as List? ?? const [])) KnownVehicle.fromJson(v as Map<String, dynamic>)],
      );

  static final empty = GateSnapshot(takenAt: DateTime.fromMillisecondsSinceEpoch(0), passes: const [], staff: const []);

  Map<String, Object?> toJson() => {
        'taken_at': takenAt.toUtc().toIso8601String(),
        'passes': [for (final p in passes) p.toJson()],
        'staff': [for (final s in staff) s.toJson()],
        'gates': [for (final g in gates) g.toJson()],
        'vehicles': [for (final v in vehicles) v.toJson()],
      };

  GateSnapshot copyWith({List<VisitorPass>? passes, List<Staff>? staff}) => GateSnapshot(
        takenAt: takenAt,
        passes: passes ?? this.passes,
        staff: staff ?? this.staff,
        gates: gates,
        vehicles: vehicles,
      );

  final DateTime takenAt;
  final List<VisitorPass> passes;
  final List<Staff> staff;
  final List<Gate> gates;
  final List<KnownVehicle> vehicles;
}
