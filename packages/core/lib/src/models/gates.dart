import 'visit.dart';

/// A society's gate and what it lets through (FR-GATE-05).
class Gate {
  const Gate({
    required this.id,
    required this.name,
    this.kind = 'main',
    this.allowedKinds = VisitKind.values,
    this.allowsVehicles = true,
    this.active = true,
  });

  factory Gate.fromJson(Map<String, dynamic> j) => Gate(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String? ?? 'main',
        allowedKinds: [for (final k in (j['allowed_kinds'] as List? ?? const [])) VisitKind.parse(k as String)],
        allowsVehicles: j['allows_vehicles'] as bool? ?? true,
        active: j['active'] as bool? ?? true,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'kind': kind,
        'allowed_kinds': [for (final k in allowedKinds) k.dbName],
        'allows_vehicles': allowsVehicles,
        'active': active,
      };

  final String id;
  final String name;

  /// 'main', 'pedestrian', 'service' or 'vehicle'.
  final String kind;
  final List<VisitKind> allowedKinds;
  final bool allowsVehicles;
  final bool active;

  /// Why this gate would refuse a visitor, or null if it takes them.
  /// Same rules as `check_gate_rules` in the database.
  GateRefusal? refuses(VisitKind? kind, {bool vehicle = false}) {
    if (!active) return GateRefusal.closed;
    if (kind != null && !allowedKinds.contains(kind)) return GateRefusal.kind;
    if (vehicle && !allowsVehicles) return GateRefusal.vehicles;
    return null;
  }

  Gate copyWith({String? name, String? kind, List<VisitKind>? allowedKinds, bool? allowsVehicles, bool? active}) => Gate(
        id: id,
        name: name ?? this.name,
        kind: kind ?? this.kind,
        allowedKinds: allowedKinds ?? this.allowedKinds,
        allowsVehicles: allowsVehicles ?? this.allowsVehicles,
        active: active ?? this.active,
      );
}

enum GateRefusal { closed, kind, vehicles }

enum AlertKind {
  sos,
  medical,
  fire,
  security;

  static AlertKind parse(String s) => AlertKind.values.byName(s);
}

/// An SOS from a flat, or an alarm for the whole society (FR-GATE-07).
class Alert {
  const Alert({
    required this.id,
    required this.societyId,
    required this.kind,
    required this.createdAt,
    this.unitId,
    this.unitLabel,
    this.note,
    this.raisedBy,
    this.acknowledgedAt,
    this.resolvedAt,
  });

  factory Alert.fromJson(Map<String, dynamic> j, {String? unitLabel}) => Alert(
        id: j['id'] as String,
        societyId: j['society_id'] as String,
        kind: AlertKind.parse(j['kind'] as String),
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        unitId: j['unit_id'] as String?,
        unitLabel: unitLabel,
        note: j['note'] as String?,
        raisedBy: j['raised_by'] as String?,
        acknowledgedAt: j['acknowledged_at'] == null ? null : DateTime.parse(j['acknowledged_at'] as String).toLocal(),
        resolvedAt: j['resolved_at'] == null ? null : DateTime.parse(j['resolved_at'] as String).toLocal(),
      );

  final String id;
  final String societyId;
  final AlertKind kind;
  final DateTime createdAt;

  /// Null for a society-wide alarm raised at the gate.
  final String? unitId;
  final String? unitLabel;
  final String? note;
  final String? raisedBy;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;

  bool get open => resolvedAt == null;
  bool get societyWide => unitId == null;

  Alert copyWith({DateTime? acknowledgedAt, DateTime? resolvedAt}) => Alert(
        id: id,
        societyId: societyId,
        kind: kind,
        createdAt: createdAt,
        unitId: unitId,
        unitLabel: unitLabel,
        note: note,
        raisedBy: raisedBy,
        acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
        resolvedAt: resolvedAt ?? this.resolvedAt,
      );
}

class EmergencyContact {
  const EmergencyContact({required this.id, required this.fullName, required this.phone});

  factory EmergencyContact.fromJson(Map<String, dynamic> j) =>
      EmergencyContact(id: j['id'] as String, fullName: j['full_name'] as String, phone: j['phone'] as String);

  final String id;
  final String fullName;
  final String phone;
}

/// A resident's registered vehicle, as the guard device knows it offline.
class KnownVehicle {
  const KnownVehicle({required this.number, required this.unitLabel});

  factory KnownVehicle.fromJson(Map<String, dynamic> j) =>
      KnownVehicle(number: j['number'] as String, unitLabel: j['unit_label'] as String? ?? '');

  Map<String, Object?> toJson() => {'number': number, 'unit_label': unitLabel};

  final String number;
  final String unitLabel;
}

/// One vehicle going in or out (FR-GATE-08).
class VehicleLog {
  const VehicleLog({required this.id, required this.number, required this.checkIn, required this.at, this.unitLabel});

  final String id;
  final String number;
  final bool checkIn;
  final DateTime at;
  final String? unitLabel;
}
