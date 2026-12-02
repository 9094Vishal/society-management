import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../models/gates.dart';
import '../models/passes.dart';
import '../models/visit.dart';
import 'society_repository.dart';

/// The gate: guards log visitors, residents decide, everyone sees changes
/// live (FR-GATE-02, NFR-01).
abstract interface class GateRepository {
  /// Live list of a flat's recent visits, newest first.
  Stream<List<Visit>> watchUnitVisits(String unitId, {String? unitLabel});

  /// Live list of a society's recent visits, newest first (the guard's view).
  Stream<List<Visit>> watchSocietyVisits(String societyId);

  Future<List<UnitOption>> units(String societyId);

  /// Saves the visit (and photo), then asks the server to notify the flat.
  /// Safe to retry with the same [NewVisit.id].
  Future<Visit> logVisit(NewVisit visit);

  /// Resident's answer: approved, denied or leftAtGate.
  Future<void> decide(String visitId, VisitStatus decision);

  /// Safe to retry: an action that already happened is not an error.
  Future<void> guardAction(String visitId, GuardAction action);
  Future<Uint8List?> photo(String path);

  /// Live passes and active staff, for checking codes offline (FR-GATE-06).
  Future<GateSnapshot> snapshot(String societyId);

  /// Accepts a pre-approval code. [recordedOffline]: the guard let the person
  /// in earlier without network; keep the entry even past the use limit.
  Future<Visit> usePass(String societyId, String code,
      {required String clientId, required DateTime at, required bool recordedOffline, String? gateId});

  /// Daily help checking in (or out) with their code (FR-GATE-04).
  Future<Visit> staffCheck(String societyId, String code,
      {required bool checkIn, required String clientId, required DateTime at, String? gateId});

  /// A vehicle going in or out (FR-GATE-08). [number] is normalised.
  Future<VehicleLog> logVehicle(String societyId, String number,
      {required bool checkIn, required String clientId, required DateTime at, String? gateId});

  /// Live list of recent alerts the caller may see (FR-GATE-07).
  Stream<List<Alert>> watchAlerts(String societyId);
  Future<Alert> raiseSos(String unitId, AlertKind kind, {String? note});
  Future<Alert> raiseAlarm(String societyId, AlertKind kind, {String? note, String? gateId});
  Future<void> acknowledgeAlert(String alertId);
  Future<void> resolveAlert(String alertId);
}

class SupabaseGateRepository implements GateRepository {
  SupabaseGateRepository(this._db);
  final SupabaseClient _db;
  final Map<String, Map<String, String>> _labels = {};

  /// Server refusals become [SocietyRepositoryException]. Anything else (no
  /// network, timeouts) is left as is, so the offline queue retries it.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    } on StorageException catch (e) {
      throw SocietyRepositoryException(e.message);
    }
  }

  Future<Map<String, String>> _unitLabels(String societyId) async =>
      _labels[societyId] ??= {for (final u in await units(societyId)) u.id: u.label};

  @override
  Stream<List<Visit>> watchUnitVisits(String unitId, {String? unitLabel}) => _db
      .from('visits')
      .stream(primaryKey: ['id'])
      .eq('unit_id', unitId)
      .order('created_at')
      .limit(50)
      .map((rows) => [for (final r in rows) Visit.fromJson(r, unitLabel: unitLabel)]);

  @override
  Stream<List<Visit>> watchSocietyVisits(String societyId) async* {
    final labels = await _unitLabels(societyId);
    yield* _db
        .from('visits')
        .stream(primaryKey: ['id'])
        .eq('society_id', societyId)
        .order('created_at')
        .limit(100)
        .map((rows) => [for (final r in rows) Visit.fromJson(r, unitLabel: labels[r['unit_id']])]);
  }

  @override
  Future<List<UnitOption>> units(String societyId) => _guard(() async {
        final rows = await _db.from('units').select('id, number, blocks(name)').eq('society_id', societyId);
        final list = [
          for (final r in rows)
            UnitOption(r['id'] as String,
                (r['blocks'] as Map?)?['name'] == null ? r['number'] as String : '${r['blocks']['name']}-${r['number']}'),
        ]..sort((a, b) => a.label.compareTo(b.label));
        return list;
      });

  @override
  Future<Visit> logVisit(NewVisit v) => _guard(() async {
        final id = v.id ?? newUuid();
        // Already saved by an earlier attempt from the offline queue.
        final existing = await _db.from('visits').select().eq('id', id).maybeSingle();
        if (existing != null) return Visit.fromJson(existing);
        String? photoPath;
        if (v.photoJpeg != null) {
          photoPath = '${v.societyId}/$id.jpg';
          await _db.storage.from('visitor-photos').uploadBinary(photoPath, Uint8List.fromList(v.photoJpeg!),
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
        }
        final gate = v.gateId != null
            ? null
            : await _db.from('gates').select('id').eq('society_id', v.societyId).order('name').limit(1).maybeSingle();
        final row = await _db
            .from('visits')
            .insert({
              'id': id,
              'client_id': id,
              'society_id': v.societyId,
              'unit_id': v.unitId,
              'gate_id': v.gateId ?? gate?['id'],
              'kind': v.kind.dbName,
              'visitor_name': v.visitorName,
              'visitor_phone': v.visitorPhone,
              'purpose': v.purpose,
              'vehicle_number': v.vehicleNumber,
              'photo_path': photoPath,
              'logged_by': _db.auth.currentUser?.id,
            })
            .select()
            .single();
        // Push/SMS. If it fails, the resident still sees the request live in the app.
        if (row['status'] == 'pending') {
          unawaited(_db.functions
              .invoke('notify-visit', body: {'visit_id': id})
              .then((_) {}, onError: (Object e) => debugPrint('notify-visit failed: $e')));
        }
        final labels = await _unitLabels(v.societyId);
        return Visit.fromJson(row, unitLabel: labels[v.unitId]);
      });

  @override
  Future<void> decide(String visitId, VisitStatus decision) => _guard(
      () => _db.rpc<void>('decide_visit', params: {'p_visit': visitId, 'p_decision': decision.dbName}));

  @override
  Future<void> guardAction(String visitId, GuardAction action) => _guard(
      () => _db.rpc<void>('guard_visit_action', params: {'p_visit': visitId, 'p_action': action.dbName}));

  @override
  Future<Uint8List?> photo(String path) async {
    final bucket = path.contains('/staff/') ? 'staff-photos' : 'visitor-photos';
    try {
      return await _db.storage.from(bucket).download(path);
    } on StorageException {
      return null;
    }
  }

  @override
  Future<GateSnapshot> snapshot(String societyId) => _guard(() async => GateSnapshot.fromJson(
      await _db.rpc<Map<String, dynamic>>('gate_offline_snapshot', params: {'p_society': societyId})));

  @override
  Future<Visit> usePass(String societyId, String code,
          {required String clientId, required DateTime at, required bool recordedOffline, String? gateId}) =>
      _guard(() async => Visit.fromJson(await _db.rpc<Map<String, dynamic>>('use_pass', params: {
            'p_society': societyId,
            'p_code': code,
            'p_client_id': clientId,
            'p_at': at.toUtc().toIso8601String(),
            'p_recorded_offline': recordedOffline,
            'p_gate': gateId,
          })));

  @override
  Future<Visit> staffCheck(String societyId, String code,
          {required bool checkIn, required String clientId, required DateTime at, String? gateId}) =>
      _guard(() async => Visit.fromJson(await _db.rpc<Map<String, dynamic>>('staff_check', params: {
            'p_society': societyId,
            'p_code': code,
            'p_direction': checkIn ? 'in' : 'out',
            'p_client_id': clientId,
            'p_at': at.toUtc().toIso8601String(),
            'p_gate': gateId,
          })));

  @override
  Future<VehicleLog> logVehicle(String societyId, String number,
          {required bool checkIn, required String clientId, required DateTime at, String? gateId}) =>
      _guard(() async {
        final r = await _db.rpc<Map<String, dynamic>>('log_vehicle', params: {
          'p_society': societyId,
          'p_number': number,
          'p_direction': checkIn ? 'in' : 'out',
          'p_client_id': clientId,
          'p_at': at.toUtc().toIso8601String(),
          'p_gate': gateId,
        });
        final labels = await _unitLabels(societyId);
        return VehicleLog(
          id: r['id'] as String,
          number: r['number'] as String,
          checkIn: r['direction'] == 'in',
          at: DateTime.parse(r['at'] as String).toLocal(),
          unitLabel: labels[r['unit_id']],
        );
      });

  @override
  Stream<List<Alert>> watchAlerts(String societyId) async* {
    final labels = await _unitLabels(societyId);
    yield* _db
        .from('alerts')
        .stream(primaryKey: ['id'])
        .eq('society_id', societyId)
        .order('created_at')
        .limit(30)
        .map((rows) => [for (final r in rows) Alert.fromJson(r, unitLabel: labels[r['unit_id']])]);
  }

  void _notifyAlert(String id) => unawaited(_db.functions
      .invoke('notify-alert', body: {'alert_id': id})
      .then((_) {}, onError: (Object e) => debugPrint('notify-alert failed: $e')));

  @override
  Future<Alert> raiseSos(String unitId, AlertKind kind, {String? note}) => _guard(() async {
        final a = Alert.fromJson(await _db.rpc<Map<String, dynamic>>('raise_sos',
            params: {'p_unit': unitId, 'p_kind': kind.name, 'p_note': note}));
        _notifyAlert(a.id);
        return a;
      });

  @override
  Future<Alert> raiseAlarm(String societyId, AlertKind kind, {String? note, String? gateId}) => _guard(() async {
        final a = Alert.fromJson(await _db.rpc<Map<String, dynamic>>('raise_alarm',
            params: {'p_society': societyId, 'p_kind': kind.name, 'p_note': note, 'p_gate': gateId}));
        _notifyAlert(a.id);
        return a;
      });

  @override
  Future<void> acknowledgeAlert(String alertId) =>
      _guard(() => _db.rpc<void>('acknowledge_alert', params: {'p_alert': alertId}));

  @override
  Future<void> resolveAlert(String alertId) => _guard(() => _db.rpc<void>('resolve_alert', params: {'p_alert': alertId}));
}

/// What the demo gate throws when [DemoGateRepository.offline] is on.
class DemoNetworkException implements Exception {
  const DemoNetworkException();
  @override
  String toString() => 'no network';
}

/// In-memory gate for demo mode and tests. Guard and resident screens share
/// one instance, so a visit logged as the guard appears for the resident.
/// Follows the same rules as the database functions.
class DemoGateRepository implements GateRepository {
  DemoGateRepository({List<UnitOption> units = defaultUnits}) : _units = units;

  static const defaultUnits = [
    UnitOption('demo-unit', 'A-101'),
    UnitOption('demo-unit-102', 'A-102'),
    UnitOption('demo-unit-201', 'B-201'),
    UnitOption('demo-unit-202', 'B-202'),
  ];

  final List<UnitOption> _units;
  final List<Visit> _visits = [];
  final Map<String, List<int>> _photos = {};
  final _changes = StreamController<void>.broadcast();

  final List<VisitorPass> passes = [];
  final List<Staff> staff = [];
  final Map<String, DeliveryRule> deliveryRules = {};
  final Map<String, Visit> _ops = {};
  final List<Alert> alerts = [];
  final List<VehicleLog> vehicleLogs = [];

  /// Residents' registered vehicles (the demo resident repository adds to this).
  final List<KnownVehicle> knownVehicles = [];

  static const defaultGates = [
    Gate(id: 'gate-main', name: 'Main gate'),
    Gate(
      id: 'gate-service',
      name: 'Service gate',
      kind: 'service',
      allowedKinds: [VisitKind.delivery, VisitKind.service, VisitKind.dailyHelp],
      allowsVehicles: false,
    ),
  ];
  List<Gate> gates = List.of(defaultGates);

  void _checkGate(String? gateId, VisitKind? kind, {bool vehicle = false}) {
    if (gateId == null) return;
    final g = gates.where((g) => g.id == gateId).firstOrNull;
    if (g == null) throw const SocietyRepositoryException('gate not found');
    final refusal = g.refuses(kind, vehicle: vehicle);
    if (refusal != null) throw SocietyRepositoryException('${g.name} refuses: ${refusal.name}');
  }

  /// Set to true to make every call fail as if the network were down.
  bool offline = false;

  List<Visit> get visits => List.unmodifiable(_visits);

  void _network() {
    if (offline) throw const DemoNetworkException();
  }

  /// Tells live lists that passes or staff changed.
  void notify() => _changes.add(null);

  Stream<List<Visit>> _watch(bool Function(Visit) where) async* {
    List<Visit> snapshot() => _visits.where(where).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Stream<List<Visit>> watchUnitVisits(String unitId, {String? unitLabel}) => _watch((v) => v.unitId == unitId);

  @override
  Stream<List<Visit>> watchSocietyVisits(String societyId) => _watch((v) => v.societyId == societyId);

  @override
  Future<List<UnitOption>> units(String societyId) async => _units;

  String? labelOf(String? unitId) => _units.where((u) => u.id == unitId).firstOrNull?.label;

  void _replace(String id, Visit Function(Visit) change) {
    final i = _visits.indexWhere((v) => v.id == id);
    if (i < 0) throw const SocietyRepositoryException('visit not found');
    _visits[i] = change(_visits[i]);
    _changes.add(null);
  }

  @override
  Future<Visit> logVisit(NewVisit v) async {
    _network();
    final id = v.id ?? newUuid();
    final existing = _visits.where((x) => x.id == id).firstOrNull;
    if (existing != null) return existing;
    _checkGate(v.gateId, v.kind, vehicle: v.vehicleNumber != null);
    final rule = v.kind == VisitKind.delivery ? deliveryRules[v.unitId] ?? DeliveryRule.ask : DeliveryRule.ask;
    if (v.photoJpeg != null) _photos['${v.societyId}/$id.jpg'] = v.photoJpeg!;
    final visit = Visit(
      id: id,
      societyId: v.societyId,
      unitId: v.unitId,
      unitLabel: labelOf(v.unitId),
      visitorName: v.visitorName,
      visitorPhone: v.visitorPhone,
      purpose: v.purpose,
      vehicleNumber: v.vehicleNumber,
      photoPath: v.photoJpeg == null ? null : '${v.societyId}/$id.jpg',
      kind: v.kind,
      status: switch (rule) {
        DeliveryRule.ask => VisitStatus.pending,
        DeliveryRule.leaveAtGate => VisitStatus.leftAtGate,
        DeliveryRule.allowIn => VisitStatus.approved,
      },
      decisionChannel: rule == DeliveryRule.ask ? null : 'household_rule',
      createdAt: DateTime.now(),
    );
    _visits.add(visit);
    _changes.add(null);
    return visit;
  }

  @override
  Future<void> decide(String visitId, VisitStatus decision) async {
    _network();
    final v = _visits.firstWhere((v) => v.id == visitId);
    if (v.status != VisitStatus.pending) {
      throw const SocietyRepositoryException('visit not found, already decided, or not for your unit');
    }
    _replace(visitId, (v) => v.copyWith(status: decision, decisionChannel: 'app', decidedAt: DateTime.now()));
  }

  @override
  Future<void> guardAction(String visitId, GuardAction action) async {
    _network();
    final v = _visits.firstWhere((v) => v.id == visitId);
    final alreadyDone = switch (action) {
      GuardAction.letIn => v.status == VisitStatus.inside,
      GuardAction.exit => v.status == VisitStatus.exited,
      GuardAction.parcelCollected => v.collectedAt != null,
      _ => false,
    };
    if (alreadyDone) return;
    if (!GuardAction.availableFor(v).contains(action)) {
      throw SocietyRepositoryException('cannot ${action.dbName.replaceAll('_', ' ')} a visit that is ${v.status.dbName}');
    }
    final now = DateTime.now();
    _replace(visitId, (v) => switch (action) {
          GuardAction.approvedByCall => v.copyWith(status: VisitStatus.approved, decisionChannel: 'guard_call', decidedAt: now),
          GuardAction.deniedByCall => v.copyWith(status: VisitStatus.denied, decisionChannel: 'guard_call', decidedAt: now),
          GuardAction.cancel => v.copyWith(status: VisitStatus.expired),
          GuardAction.letIn => v.copyWith(status: VisitStatus.inside, enteredAt: now),
          GuardAction.exit => v.copyWith(status: VisitStatus.exited, exitedAt: now),
          GuardAction.parcelCollected => v.copyWith(collectedAt: now),
        });
  }

  @override
  Future<Uint8List?> photo(String path) async => _photos[path] == null ? null : Uint8List.fromList(_photos[path]!);

  @override
  Future<GateSnapshot> snapshot(String societyId) async {
    _network();
    final now = DateTime.now();
    return GateSnapshot(
      takenAt: now,
      passes: [for (final p in passes) if (p.isValidAt(now) || (!p.revoked && p.validFrom.isAfter(now))) p],
      staff: [for (final s in staff) if (s.active) s],
      gates: gates,
      vehicles: knownVehicles,
    );
  }

  @override
  Future<Visit> usePass(String societyId, String code,
      {required String clientId, required DateTime at, required bool recordedOffline, String? gateId}) async {
    _network();
    if (_ops[clientId] != null) return _ops[clientId]!;
    final i = passes.lastIndexWhere(
        (p) => p.code == code && !p.revoked && !at.isBefore(p.validFrom) && !at.isAfter(p.validUntil));
    if (i < 0) throw SocietyRepositoryException('code $code is not valid now');
    final p = passes[i];
    if (p.usedUp && !recordedOffline) throw SocietyRepositoryException('code $code has already been used');
    _checkGate(gateId, p.kind);
    passes[i] = p.withUse();
    final visit = Visit(
      id: clientId,
      societyId: societyId,
      unitId: p.unitId,
      unitLabel: p.unitLabel ?? labelOf(p.unitId),
      visitorName: p.guestName,
      kind: p.kind,
      status: VisitStatus.inside,
      decisionChannel: 'pre_approved',
      createdAt: at,
      decidedAt: at,
      enteredAt: at,
      overLimit: p.usedUp,
    );
    _visits.add(visit);
    _ops[clientId] = visit;
    _changes.add(null);
    return visit;
  }

  @override
  Future<Visit> staffCheck(String societyId, String code,
      {required bool checkIn, required String clientId, required DateTime at, String? gateId}) async {
    _network();
    if (_ops[clientId] != null) return _ops[clientId]!;
    _checkGate(gateId, VisitKind.dailyHelp);
    final si = staff.indexWhere((s) => s.entryCode == code && s.active);
    if (si < 0) throw SocietyRepositoryException('code $code is not valid now');
    final s = staff[si];
    final open = _visits.lastIndexWhere((v) => v.staffId == s.id && v.status == VisitStatus.inside);
    Visit visit;
    if (!checkIn && open >= 0) {
      visit = _visits[open] = _visits[open].copyWith(status: VisitStatus.exited, exitedAt: at);
    } else {
      visit = Visit(
        id: clientId,
        societyId: societyId,
        staffId: s.id,
        visitorName: s.fullName,
        kind: VisitKind.dailyHelp,
        status: checkIn ? VisitStatus.inside : VisitStatus.exited,
        decisionChannel: 'staff_code',
        createdAt: at,
        enteredAt: checkIn ? at : null,
        exitedAt: checkIn ? null : at,
      );
      _visits.add(visit);
    }
    staff[si] = s.withInside(checkIn);
    _ops[clientId] = visit;
    _changes.add(null);
    return visit;
  }

  @override
  Future<VehicleLog> logVehicle(String societyId, String number,
      {required bool checkIn, required String clientId, required DateTime at, String? gateId}) async {
    _network();
    final done = vehicleLogs.where((l) => l.id == clientId).firstOrNull;
    if (done != null) return done;
    _checkGate(gateId, null, vehicle: true);
    final log = VehicleLog(
      id: clientId,
      number: number,
      checkIn: checkIn,
      at: at,
      unitLabel: knownVehicles.where((v) => v.number == number).firstOrNull?.unitLabel,
    );
    vehicleLogs.add(log);
    return log;
  }

  @override
  Stream<List<Alert>> watchAlerts(String societyId) async* {
    List<Alert> snapshot() =>
        alerts.where((a) => a.societyId == societyId).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    yield snapshot();
    await for (final _ in _changes.stream) {
      yield snapshot();
    }
  }

  @override
  Future<Alert> raiseSos(String unitId, AlertKind kind, {String? note}) async {
    _network();
    final open = alerts.where((a) => a.unitId == unitId && a.kind == kind && a.open).firstOrNull;
    if (open != null) return open;
    final a = Alert(
      id: newUuid(),
      societyId: 'demo-society',
      kind: kind,
      createdAt: DateTime.now(),
      unitId: unitId,
      unitLabel: labelOf(unitId),
      note: note,
    );
    alerts.add(a);
    _changes.add(null);
    return a;
  }

  @override
  Future<Alert> raiseAlarm(String societyId, AlertKind kind, {String? note, String? gateId}) async {
    _network();
    final a = Alert(id: newUuid(), societyId: societyId, kind: kind, createdAt: DateTime.now(), note: note);
    alerts.add(a);
    _changes.add(null);
    return a;
  }

  void _updateAlert(String id, Alert Function(Alert) change) {
    final i = alerts.indexWhere((a) => a.id == id);
    if (i < 0) throw const SocietyRepositoryException('alert not found');
    alerts[i] = change(alerts[i]);
    _changes.add(null);
  }

  @override
  Future<void> acknowledgeAlert(String alertId) async {
    _network();
    _updateAlert(alertId, (a) => a.acknowledgedAt != null ? a : a.copyWith(acknowledgedAt: DateTime.now()));
  }

  @override
  Future<void> resolveAlert(String alertId) async {
    _network();
    _updateAlert(alertId, (a) => a.resolvedAt != null ? a : a.copyWith(resolvedAt: DateTime.now()));
  }
}

final gateRepositoryProvider = Provider<GateRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) return SupabaseGateRepository(Supabase.instance.client);
  return DemoGateRepository();
});
