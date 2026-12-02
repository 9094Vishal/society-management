import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gates.dart';
import '../models/passes.dart';
import '../models/visit.dart';
import 'gate_repository.dart';
import 'society_repository.dart';

/// Small persistent storage. The phone app uses SharedPreferences; tests
/// use [MemoryKeyValueStore].
abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> values = {};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String? value) async => value == null ? values.remove(key) : values[key] = value;
}

/// Overridden in the phone app's main() with a SharedPreferences store.
final keyValueStoreProvider = Provider<KeyValueStore>((_) => MemoryKeyValueStore());

/// How often the guard device retries the queue and refreshes its copy of
/// passes and staff. Null turns the timer off (tests).
final gateSyncIntervalProvider = Provider<Duration?>((_) => const Duration(seconds: 20));

/// Result of checking a code on the guard device.
sealed class CodeMatch {
  const CodeMatch();
}

class PassMatch extends CodeMatch {
  const PassMatch(this.pass);
  final VisitorPass pass;
}

class StaffMatch extends CodeMatch {
  const StaffMatch(this.staff);
  final Staff staff;
}

class CodeUsedUp extends CodeMatch {
  const CodeUsedUp(this.pass);
  final VisitorPass pass;
}

class CodeInvalid extends CodeMatch {
  const CodeInvalid();
}

class GateOfflineState {
  const GateOfflineState({
    required this.snapshot,
    this.pending = const [],
    this.refused = const [],
    this.online = true,
    this.loaded = false,
    this.gateId,
  });

  /// Passes and staff as last downloaded.
  final GateSnapshot snapshot;

  /// Gate actions waiting to reach the server, oldest first.
  final List<Map<String, dynamic>> pending;

  /// Actions the server refused, with its reason, for the guard to see.
  final List<String> refused;

  /// False after a call failed for lack of network; true after one succeeds.
  final bool online;
  final bool loaded;

  /// The gate this device is at (FR-GATE-05), chosen on the device.
  final String? gateId;

  Gate? get gate => snapshot.gates.where((g) => g.id == gateId).firstOrNull;

  GateOfflineState copyWith({
    GateSnapshot? snapshot,
    List<Map<String, dynamic>>? pending,
    List<String>? refused,
    bool? online,
    bool? loaded,
    String? gateId,
  }) =>
      GateOfflineState(
        snapshot: snapshot ?? this.snapshot,
        pending: pending ?? this.pending,
        refused: refused ?? this.refused,
        online: online ?? this.online,
        loaded: loaded ?? this.loaded,
        gateId: gateId ?? this.gateId,
      );
}

/// The guard device's offline layer (FR-GATE-06, NFR-05).
///
/// Every gate action goes into a saved queue first, with an id made here
/// and the time it happened, and the queue is sent in order. The server
/// treats a repeated id as already done, so nothing is recorded twice. A
/// refusal from the server drops that action and shows the reason; a
/// network failure keeps it for the next try. Codes are checked against a
/// saved copy of live passes and staff, so the gate works with no network.
class GateOffline extends FamilyNotifier<GateOfflineState, String> {
  Timer? _timer;
  bool _flushing = false;
  DateTime? _lastRefresh;

  String get _society => arg;
  String get _snapshotKey => 'gate.snapshot.$_society';
  String get _queueKey => 'gate.queue.$_society';
  String get _gateKey => 'gate.selected.$_society';
  GateRepository get _repo => ref.read(gateRepositoryProvider);
  KeyValueStore get _store => ref.read(keyValueStoreProvider);

  @override
  GateOfflineState build(String societyId) {
    ref.onDispose(() => _timer?.cancel());
    Future.microtask(_load);
    return GateOfflineState(snapshot: GateSnapshot.empty);
  }

  Future<void> _load() async {
    final savedSnapshot = await _store.read(_snapshotKey);
    final savedQueue = await _store.read(_queueKey);
    final savedGate = await _store.read(_gateKey);
    state = state.copyWith(
      gateId: savedGate,
      snapshot: savedSnapshot == null ? null : GateSnapshot.fromJson(jsonDecode(savedSnapshot) as Map<String, dynamic>),
      pending: savedQueue == null ? null : [for (final o in jsonDecode(savedQueue) as List) o as Map<String, dynamic>],
      loaded: true,
    );
    final interval = ref.read(gateSyncIntervalProvider);
    if (interval != null) {
      _timer = Timer.periodic(interval, (_) => sync());
    }
    await sync();
  }

  /// Sends the queue, then refreshes passes and staff.
  Future<void> sync() async {
    await flush();
    if (state.online) await refreshSnapshot();
  }

  Future<void> refreshSnapshot() async {
    try {
      final snap = await _repo.snapshot(_society);
      _lastRefresh = DateTime.now();
      // Uses and check-ins still in the queue are not on the server yet.
      state = state.copyWith(snapshot: _applyPending(snap), online: true);
      await _store.write(_snapshotKey, jsonEncode(snap.toJson()));
      // No gate chosen yet (or it was removed): take the first open one.
      if (state.gate == null) {
        final first = snap.gates.where((g) => g.active).firstOrNull;
        if (first != null) await selectGate(first.id);
      }
    } on SocietyRepositoryException catch (e) {
      debugPrint('gate snapshot refused: ${e.message}');
    } catch (_) {
      state = state.copyWith(online: false);
    }
  }

  GateSnapshot _applyPending(GateSnapshot snap) {
    var passes = snap.passes;
    var staff = snap.staff;
    for (final op in state.pending) {
      if (op['type'] == 'use_pass') {
        passes = [for (final p in passes) p.code == op['code'] ? p.withUse() : p];
      } else if (op['type'] == 'staff_check') {
        staff = [for (final s in staff) s.entryCode == op['code'] ? s.withInside(op['check_in'] as bool) : s];
      }
    }
    return snap.copyWith(passes: passes, staff: staff);
  }

  Future<void> selectGate(String gateId) async {
    state = state.copyWith(gateId: gateId);
    await _store.write(_gateKey, gateId);
  }

  /// Why this device's gate would refuse a visitor, or null.
  GateRefusal? refusal(VisitKind? kind, {bool vehicle = false}) => state.gate?.refuses(kind, vehicle: vehicle);

  /// A registered resident vehicle, looked up on the device.
  KnownVehicle? knownVehicle(String number) =>
      state.snapshot.vehicles.where((v) => v.number == number).firstOrNull;

  Future<void> logVehicle(String number, {required bool checkIn}) =>
      _enqueue({'type': 'vehicle_log', 'number': number, 'check_in': checkIn});

  /// Looks a code up on the device; if unknown and the network is up,
  /// downloads fresh passes once and looks again (a pass made seconds ago).
  Future<CodeMatch> lookup(String code, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    var match = _match(code, t);
    final stale = _lastRefresh == null || t.difference(_lastRefresh!) > const Duration(seconds: 10);
    if (match is CodeInvalid && stale) {
      await refreshSnapshot();
      match = _match(code, t);
    }
    return match;
  }

  CodeMatch _match(String code, DateTime now) {
    final passes = state.snapshot.passes.where((p) => p.code == code).toList();
    final valid = passes.where((p) => p.isValidAt(now)).firstOrNull;
    if (valid != null) return PassMatch(valid);
    final usedUp = passes.where((p) => p.usedUp && !now.isBefore(p.validFrom) && !now.isAfter(p.validUntil)).firstOrNull;
    if (usedUp != null) return CodeUsedUp(usedUp);
    final staff = state.snapshot.staff.where((s) => s.entryCode == code && s.active).firstOrNull;
    if (staff != null) return StaffMatch(staff);
    return const CodeInvalid();
  }

  Future<void> admitPass(VisitorPass pass) => _enqueue(
        {'type': 'use_pass', 'code': pass.code},
        local: (s) => s.copyWith(passes: [for (final p in s.passes) p.id == pass.id ? p.withUse() : p]),
      );

  Future<void> staffCheck(Staff staff, {required bool checkIn}) => _enqueue(
        {'type': 'staff_check', 'code': staff.entryCode, 'check_in': checkIn},
        local: (s) => s.copyWith(staff: [for (final x in s.staff) x.id == staff.id ? x.withInside(checkIn) : x]),
      );

  /// Queues a walk-in visitor. Returns the visit id.
  Future<String> logVisit(NewVisit v) async {
    final id = v.id ?? newUuid();
    await _enqueue({
      'type': 'log_visit',
      'client_id': id,
      'unit_id': v.unitId,
      'visitor_name': v.visitorName,
      'kind': v.kind.dbName,
      'visitor_phone': v.visitorPhone,
      'purpose': v.purpose,
      'vehicle_number': v.vehicleNumber,
      'photo': v.photoJpeg == null ? null : base64Encode(v.photoJpeg!),
    });
    return id;
  }

  Future<void> guardAction(String visitId, GuardAction action) =>
      _enqueue({'type': 'guard_action', 'visit_id': visitId, 'action': action.dbName});

  void dismissRefused() => state = state.copyWith(refused: const []);

  Future<void> _enqueue(Map<String, dynamic> op, {GateSnapshot Function(GateSnapshot)? local}) async {
    final full = {
      'client_id': newUuid(),
      'gate_id': state.gateId,
      ...op,
      'at': DateTime.now().toUtc().toIso8601String(),
    };
    state = state.copyWith(
      pending: [...state.pending, full],
      snapshot: local == null ? null : local(state.snapshot),
    );
    await _saveQueue();
    await flush();
  }

  Future<void> _saveQueue() => _store.write(_queueKey, jsonEncode(state.pending));

  Future<void> flush() async {
    if (_flushing) return;
    _flushing = true;
    try {
      while (state.pending.isNotEmpty) {
        final op = state.pending.first;
        try {
          await _send(op);
          state = state.copyWith(pending: state.pending.skip(1).toList(), online: true);
        } on SocietyRepositoryException catch (e) {
          // Refused for good (code not valid, already decided...): drop it and say why.
          state = state.copyWith(pending: state.pending.skip(1).toList(), refused: [...state.refused, e.message], online: true);
        } catch (_) {
          state = state.copyWith(online: false);
          break;
        }
        await _saveQueue();
      }
    } finally {
      _flushing = false;
    }
  }

  Future<void> _send(Map<String, dynamic> op) async {
    final at = DateTime.parse(op['at'] as String).toLocal();
    // Sent more than 30 s after it happened: the guard acted without network.
    final late = DateTime.now().difference(at) > const Duration(seconds: 30);
    final gateId = op['gate_id'] as String?;
    switch (op['type']) {
      case 'use_pass':
        await _repo.usePass(_society, op['code'] as String,
            clientId: op['client_id'] as String, at: at, recordedOffline: late, gateId: gateId);
      case 'staff_check':
        await _repo.staffCheck(_society, op['code'] as String,
            checkIn: op['check_in'] as bool, clientId: op['client_id'] as String, at: at, gateId: gateId);
      case 'vehicle_log':
        await _repo.logVehicle(_society, op['number'] as String,
            checkIn: op['check_in'] as bool, clientId: op['client_id'] as String, at: at, gateId: gateId);
      case 'log_visit':
        await _repo.logVisit(NewVisit(
          id: op['client_id'] as String,
          societyId: _society,
          unitId: op['unit_id'] as String,
          visitorName: op['visitor_name'] as String,
          kind: VisitKind.parse(op['kind'] as String),
          visitorPhone: op['visitor_phone'] as String?,
          purpose: op['purpose'] as String?,
          vehicleNumber: op['vehicle_number'] as String?,
          photoJpeg: op['photo'] == null ? null : base64Decode(op['photo'] as String),
          gateId: gateId,
        ));
      case 'guard_action':
        await _repo.guardAction(
            op['visit_id'] as String, GuardAction.values.firstWhere((a) => a.dbName == op['action']));
    }
  }
}

final gateOfflineProvider =
    NotifierProvider.family<GateOffline, GateOfflineState, String>(GateOffline.new);
