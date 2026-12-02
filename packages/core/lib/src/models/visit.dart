import 'dart:math';

enum VisitStatus {
  pending,
  approved,
  denied,
  leftAtGate,
  inside,
  exited,
  expired;

  String get dbName => this == leftAtGate ? 'left_at_gate' : name;
  static VisitStatus parse(String s) => s == 'left_at_gate' ? leftAtGate : VisitStatus.values.byName(s);

  /// Still needs the guard's attention.
  bool get isOpen => this == pending || this == approved || this == inside;
}

enum VisitKind {
  guest,
  delivery,
  cab,
  service,
  dailyHelp;

  String get dbName => this == dailyHelp ? 'daily_help' : name;
  static VisitKind parse(String s) => s == 'daily_help' ? dailyHelp : VisitKind.values.byName(s);
}

/// What a guard can do to a visit (mirrors `guard_visit_action`).
enum GuardAction {
  approvedByCall('approved_by_call'),
  deniedByCall('denied_by_call'),
  cancel('cancel'),
  letIn('let_in'),
  exit('exit'),
  parcelCollected('parcel_collected');

  const GuardAction(this.dbName);
  final String dbName;

  /// Actions allowed from [status].
  static List<GuardAction> availableFor(Visit v) => v.parcelWaiting ? const [parcelCollected] : available(v.status);

  static List<GuardAction> available(VisitStatus status) => switch (status) {
        VisitStatus.pending => const [approvedByCall, deniedByCall, cancel],
        VisitStatus.approved => const [letIn],
        VisitStatus.inside => const [exit],
        _ => const [],
      };
}

class Visit {
  const Visit({
    required this.id,
    required this.societyId,
    required this.visitorName,
    required this.kind,
    required this.status,
    required this.createdAt,
    this.unitId,
    this.unitLabel,
    this.gateId,
    this.visitorPhone,
    this.purpose,
    this.vehicleNumber,
    this.photoPath,
    this.decisionChannel,
    this.decidedAt,
    this.enteredAt,
    this.exitedAt,
    this.collectedAt,
    this.staffId,
    this.overLimit = false,
  });

  factory Visit.fromJson(Map<String, dynamic> j, {String? unitLabel}) => Visit(
        id: j['id'] as String,
        societyId: j['society_id'] as String,
        unitId: j['unit_id'] as String?,
        unitLabel: unitLabel,
        gateId: j['gate_id'] as String?,
        visitorName: j['visitor_name'] as String,
        visitorPhone: j['visitor_phone'] as String?,
        purpose: j['purpose'] as String?,
        vehicleNumber: j['vehicle_number'] as String?,
        photoPath: j['photo_path'] as String?,
        kind: VisitKind.parse(j['kind'] as String),
        status: VisitStatus.parse(j['status'] as String),
        decisionChannel: j['decision_channel'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        decidedAt: _time(j['decided_at']),
        enteredAt: _time(j['entered_at']),
        exitedAt: _time(j['exited_at']),
        collectedAt: _time(j['collected_at']),
        staffId: j['staff_id'] as String?,
        overLimit: j['over_limit'] as bool? ?? false,
      );

  static DateTime? _time(Object? v) => v == null ? null : DateTime.parse(v as String).toLocal();

  final String id;
  final String societyId;
  final String? unitId;
  final String? unitLabel;
  final String? gateId;
  final String visitorName;
  final String? visitorPhone;
  final String? purpose;
  final String? vehicleNumber;
  final String? photoPath;
  final VisitKind kind;
  final VisitStatus status;

  /// 'app', 'guard_call' or 'pre_approved'.
  final String? decisionChannel;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final DateTime? enteredAt;
  final DateTime? exitedAt;

  /// A parcel left at the gate was handed over to the flat.
  final DateTime? collectedAt;

  /// Set for daily-help entries.
  final String? staffId;

  /// A pass used more times than allowed (accepted at two gates while offline).
  final bool overLimit;

  /// A parcel still waiting at the gate.
  bool get parcelWaiting => status == VisitStatus.leftAtGate && collectedAt == null;

  Visit copyWith(
          {VisitStatus? status,
          String? decisionChannel,
          DateTime? decidedAt,
          DateTime? enteredAt,
          DateTime? exitedAt,
          DateTime? collectedAt}) =>
      Visit(
        id: id,
        societyId: societyId,
        unitId: unitId,
        unitLabel: unitLabel,
        gateId: gateId,
        visitorName: visitorName,
        visitorPhone: visitorPhone,
        purpose: purpose,
        vehicleNumber: vehicleNumber,
        photoPath: photoPath,
        kind: kind,
        status: status ?? this.status,
        decisionChannel: decisionChannel ?? this.decisionChannel,
        createdAt: createdAt,
        decidedAt: decidedAt ?? this.decidedAt,
        enteredAt: enteredAt ?? this.enteredAt,
        exitedAt: exitedAt ?? this.exitedAt,
        collectedAt: collectedAt ?? this.collectedAt,
        staffId: staffId,
        overLimit: overLimit,
      );
}

/// What the guard enters for a walk-in visitor.
class NewVisit {
  const NewVisit({
    required this.societyId,
    required this.unitId,
    required this.visitorName,
    required this.kind,
    this.visitorPhone,
    this.purpose,
    this.vehicleNumber,
    this.photoJpeg,
    this.id,
    this.gateId,
  });

  /// The gate the guard is at (FR-GATE-05).
  final String? gateId;

  /// Set when the visit was queued offline, so a retry reuses it.
  final String? id;
  final String societyId;
  final String unitId;
  final String visitorName;
  final VisitKind kind;
  final String? visitorPhone;
  final String? purpose;
  final String? vehicleNumber;
  final List<int>? photoJpeg;
}

/// A flat the guard can pick.
class UnitOption {
  const UnitOption(this.id, this.label);
  final String id;
  final String label;
}

/// Random (version 4) UUID, so a visit's id is known before it is saved:
/// the photo is stored under it, and offline retries (sprint 4) reuse it.
String newUuid() {
  final r = Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}
