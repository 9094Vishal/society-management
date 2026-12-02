import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../import/unit_import.dart';
import '../models/flat.dart';
import 'billing_repository.dart';
import '../models/gates.dart';
import '../models/passes.dart';
import '../models/roles.dart';
import '../models/society.dart';

/// Everything the apps need for societies, flats and memberships.
abstract interface class SocietyRepository {
  /// Turns invites for the signed-in mobile number into memberships.
  Future<int> claimInvites();
  Future<List<Membership>> myMemberships();

  /// Returns the new society's id. The caller becomes its admin.
  Future<String> createSociety(NewSociety society);
  Future<List<RosterEntry>> roster(String societyId);

  /// All-or-nothing; throws [SocietyRepositoryException] if the server rejects a row.
  Future<ImportSummary> importUnits(String societyId, List<UnitImportRow> rows);

  /// Sends SMS invites not yet sent (FR-SET-04).
  Future<SendInvitesResult> sendInvites(String societyId);
  Future<bool> requiresApproval(String societyId);
  Future<void> setRequiresApproval(String societyId, bool value);
  Future<List<ApprovalRequest>> awaitingApproval(String societyId);
  Future<void> reviewInvite(String inviteId, {required bool approve});

  /// All daily help in the society, for police verification (FR-GATE-04).
  Future<List<Staff>> staff(String societyId);
  Future<void> setPoliceVerification(String staffId, PoliceVerification status);

  /// Gates and their rules (FR-GATE-05). [saveGate] creates when id is empty.
  Future<List<Gate>> gates(String societyId);
  Future<void> saveGate(String societyId, Gate gate);

  /// Days to keep visitor records and photos (FR-GATE-09).
  Future<({int visits, int photos})> retention(String societyId);
  Future<void> setRetention(String societyId, {required int visits, required int photos});
}

class SocietyRepositoryException implements Exception {
  const SocietyRepositoryException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Uses the database functions in supabase/migrations/20270118000000_society_setup.sql.
class SupabaseSocietyRepository implements SocietyRepository {
  SupabaseSocietyRepository(this._db);
  final SupabaseClient _db;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    }
  }

  @override
  Future<int> claimInvites() => _guard(() async => (await _db.rpc<int>('claim_invites')));

  @override
  Future<List<Membership>> myMemberships() => _guard(() async {
        final rows = await _db.from('my_memberships').select().order('society_name');
        return rows.map(Membership.fromJson).toList();
      });

  @override
  Future<String> createSociety(NewSociety s) => _guard(() async => await _db.rpc<String>('create_society', params: {
            'p_name': s.name,
            'p_state_code': s.stateCode,
            'p_city': s.city,
            'p_legal_name': s.legalName,
            'p_registration_number': s.registrationNumber,
            'p_address': s.address,
          }));

  @override
  Future<List<RosterEntry>> roster(String societyId) => _guard(() async {
        final rows = await _db
            .from('unit_roster')
            .select()
            .eq('society_id', societyId)
            .order('block', nullsFirst: false)
            .order('number');
        return rows.map(RosterEntry.fromJson).toList();
      });

  @override
  Future<ImportSummary> importUnits(String societyId, List<UnitImportRow> rows) => _guard(() async {
        final result = await _db.rpc<Map<String, dynamic>>('import_units', params: {
          'p_society': societyId,
          'p_rows': [for (final r in rows) r.toJson()],
        });
        return ImportSummary.fromJson(result);
      });

  @override
  Future<SendInvitesResult> sendInvites(String societyId) async {
    try {
      final res = await _db.functions.invoke('send-invites', body: {'society_id': societyId});
      final data = res.data as Map<String, dynamic>;
      return SendInvitesResult(sent: (data['sent'] as num).toInt(), failed: (data['failed'] as num).toInt());
    } on FunctionException catch (e) {
      final details = e.details;
      throw SocietyRepositoryException(details is Map ? '${details['error']}' : '$details');
    }
  }

  @override
  Future<bool> requiresApproval(String societyId) => _guard(() async =>
      (await _db.from('societies').select('require_member_approval').eq('id', societyId).single())['require_member_approval'] as bool);

  @override
  Future<void> setRequiresApproval(String societyId, bool value) =>
      _guard(() => _db.from('societies').update({'require_member_approval': value}).eq('id', societyId));

  @override
  Future<List<ApprovalRequest>> awaitingApproval(String societyId) => _guard(() async {
        final rows = await _db.from('invites_awaiting_approval').select().eq('society_id', societyId).order('created_at');
        return rows.map(ApprovalRequest.fromJson).toList();
      });

  @override
  Future<void> reviewInvite(String inviteId, {required bool approve}) =>
      _guard(() => _db.rpc<void>('review_invite', params: {'p_invite': inviteId, 'p_approve': approve}));

  @override
  Future<List<Staff>> staff(String societyId) => _guard(() async {
        final rows =
            await _db.from('staff').select().eq('society_id', societyId).eq('active', true).order('full_name');
        return rows.map(Staff.fromJson).toList();
      });

  @override
  Future<void> setPoliceVerification(String staffId, PoliceVerification status) => _guard(() =>
      _db.rpc<void>('set_police_verification', params: {'p_staff': staffId, 'p_status': status.dbName}));

  @override
  Future<List<Gate>> gates(String societyId) => _guard(() async =>
      (await _db.from('gates').select().eq('society_id', societyId).order('name')).map(Gate.fromJson).toList());

  @override
  Future<void> saveGate(String societyId, Gate gate) => _guard(() async {
        final row = {...gate.toJson(), 'society_id': societyId}..remove('id');
        if (gate.id.isEmpty) {
          await _db.from('gates').insert(row);
        } else {
          await _db.from('gates').update(row).eq('id', gate.id);
        }
      });

  @override
  Future<({int visits, int photos})> retention(String societyId) => _guard(() async {
        final r = await _db.from('societies').select('visit_retention_days, photo_retention_days').eq('id', societyId).single();
        return (visits: r['visit_retention_days'] as int, photos: r['photo_retention_days'] as int);
      });

  @override
  Future<void> setRetention(String societyId, {required int visits, required int photos}) => _guard(() => _db
      .from('societies')
      .update({'visit_retention_days': visits, 'photo_retention_days': photos}).eq('id', societyId));
}

/// In-memory stand-in used when no backend is configured, so every screen
/// can be tried and tested. Follows the same rules as the database functions.
class DemoSocietyRepository implements SocietyRepository {
  DemoSocietyRepository({List<Membership> memberships = const []}) : _memberships = [...memberships];

  final List<Membership> _memberships;
  final Map<String, List<_DemoUnit>> _units = {};
  var _nextId = 1;

  String _id(String prefix) => '$prefix-${_nextId++}';

  final Map<String, bool> _requireApproval = {};
  final Map<String, List<ApprovalRequest>> _approvals = {};

  /// Lets demo screens show an approval request.
  void addApprovalRequest(String societyId, ApprovalRequest request) =>
      _approvals.putIfAbsent(societyId, () => []).add(request);

  @override
  Future<int> claimInvites() async => 0;

  @override
  Future<SendInvitesResult> sendInvites(String societyId) async {
    var sent = 0;
    for (final u in _units[societyId] ?? <_DemoUnit>[]) {
      sent += u.unsent;
      u.unsent = 0;
    }
    return SendInvitesResult(sent: sent, failed: 0);
  }

  @override
  Future<bool> requiresApproval(String societyId) async => _requireApproval[societyId] ?? false;

  @override
  Future<void> setRequiresApproval(String societyId, bool value) async => _requireApproval[societyId] = value;

  @override
  Future<List<ApprovalRequest>> awaitingApproval(String societyId) async => List.of(_approvals[societyId] ?? const []);

  @override
  Future<void> reviewInvite(String inviteId, {required bool approve}) async {
    for (final list in _approvals.values) {
      list.removeWhere((r) => r.id == inviteId);
    }
  }

  /// Flats as the demo billing sees them (area; tenanted if a tenant was invited).
  List<DemoBillingUnit> billingUnits() => [
        for (final list in _units.values)
          for (final u in list)
            DemoBillingUnit(
                id: u.id, label: u.block == null ? u.number : '${u.block}-${u.number}', areaSqft: u.area, tenanted: u.tenantPhone != null),
      ];

  /// Demo staff, keyed by society.
  final Map<String, List<Staff>> demoStaff = {};
  final Map<String, List<Gate>> demoGates = {};
  final Map<String, ({int visits, int photos})> _retention = {};

  @override
  Future<List<Gate>> gates(String societyId) async =>
      List.of(demoGates[societyId] ?? [const Gate(id: 'gate-main', name: 'Main gate')]);

  @override
  Future<void> saveGate(String societyId, Gate gate) async {
    if (gate.name.trim().isEmpty) throw const SocietyRepositoryException('gate name is required');
    if (gate.allowedKinds.isEmpty) throw const SocietyRepositoryException('a gate must take someone');
    final list = demoGates[societyId] ??= [const Gate(id: 'gate-main', name: 'Main gate')];
    if (gate.id.isEmpty) {
      list.add(Gate(
          id: 'gate-${list.length + 1}',
          name: gate.name,
          kind: gate.kind,
          allowedKinds: gate.allowedKinds,
          allowsVehicles: gate.allowsVehicles,
          active: gate.active));
    } else {
      list[list.indexWhere((g) => g.id == gate.id)] = gate;
    }
  }

  @override
  Future<({int visits, int photos})> retention(String societyId) async => _retention[societyId] ?? (visits: 365, photos: 90);

  @override
  Future<void> setRetention(String societyId, {required int visits, required int photos}) async {
    if (visits < 30 || visits > 365 || photos < 7 || photos > 90) {
      throw const SocietyRepositoryException('retention out of range');
    }
    _retention[societyId] = (visits: visits, photos: photos);
  }

  @override
  Future<List<Staff>> staff(String societyId) async => List.of(demoStaff[societyId] ?? const []);

  @override
  Future<void> setPoliceVerification(String staffId, PoliceVerification status) async {
    for (final list in demoStaff.values) {
      for (var i = 0; i < list.length; i++) {
        final s = list[i];
        if (s.id == staffId) {
          list[i] = Staff(
              id: s.id,
              fullName: s.fullName,
              service: s.service,
              entryCode: s.entryCode,
              verification: status,
              phone: s.phone,
              units: s.units);
        }
      }
    }
  }

  @override
  Future<List<Membership>> myMemberships() async => List.unmodifiable(_memberships);

  @override
  Future<String> createSociety(NewSociety s) async {
    if (s.name.trim().isEmpty || s.city.trim().isEmpty) {
      throw const SocietyRepositoryException('society name and city are required');
    }
    final id = _id('society');
    _memberships.add(Membership(
        id: _id('membership'), societyId: id, societyName: s.name.trim(), city: s.city.trim(), role: MemberRole.admin));
    _units[id] = [];
    return id;
  }

  bool _manages(String societyId) =>
      _memberships.any((m) => m.societyId == societyId && m.role.canManageSociety);

  @override
  Future<List<RosterEntry>> roster(String societyId) async {
    final units = [...?_units[societyId]]
      ..sort((a, b) => '${a.block ?? '\u{FFFF}'}|${a.number}'.compareTo('${b.block ?? '\u{FFFF}'}|${b.number}'));
    return [
      for (final u in units)
        RosterEntry(
          id: u.id,
          block: u.block,
          number: u.number,
          floor: u.floor,
          carpetAreaSqft: u.area,
          unitType: u.type,
          owners: u.owner,
          tenants: u.tenant,
          pendingInvites: (u.ownerPhone != null ? 1 : 0) + (u.tenantPhone != null ? 1 : 0),
          unsentInvites: u.unsent,
        ),
    ];
  }

  @override
  Future<ImportSummary> importUnits(String societyId, List<UnitImportRow> rows) async {
    if (!_manages(societyId)) {
      throw const SocietyRepositoryException('only the committee or manager can import members');
    }
    final units = _units.putIfAbsent(societyId, () => []);
    final blocksBefore = units.map((u) => u.block).whereType<String>().toSet();
    var created = 0, updated = 0, invites = 0, balances = 0;
    for (final r in rows) {
      final existing = units.where((u) => u.block == r.block && u.number == r.number).firstOrNull;
      final unit = existing ?? _DemoUnit(_id('unit'), r.block, r.number);
      if (existing == null) {
        units.add(unit);
        created++;
      } else {
        updated++;
      }
      unit
        ..floor = r.floor ?? unit.floor
        ..area = r.carpetAreaSqft ?? unit.area
        ..type = r.unitType ?? unit.type;
      if (r.ownerPhone != null) {
        unit
          ..owner = r.ownerName ?? r.ownerPhone
          ..ownerPhone = r.ownerPhone
          ..unsent += 1;
        invites++;
      }
      if (r.tenantPhone != null) {
        unit
          ..tenant = r.tenantName ?? r.tenantPhone
          ..tenantPhone = r.tenantPhone
          ..unsent += 1;
        invites++;
      }
      if (r.openingBalancePaise != 0 && !unit.balancePosted) {
        unit.balancePosted = true;
        balances++;
      }
    }
    final blocksAfter = units.map((u) => u.block).whereType<String>().toSet();
    return ImportSummary(
      blocksCreated: blocksAfter.difference(blocksBefore).length,
      unitsCreated: created,
      unitsUpdated: updated,
      invites: invites,
      openingBalancesPosted: balances,
    );
  }
}

class _DemoUnit {
  _DemoUnit(this.id, this.block, this.number);
  final String id;
  final String? block;
  final String number;
  int? floor;
  double? area;
  String? type;
  String? owner, ownerPhone, tenant, tenantPhone;
  bool balancePosted = false;
  int unsent = 0;
}

/// Apps override this in demo mode to start with sample memberships.
final demoMembershipsProvider = Provider<List<Membership>>((_) => const []);

final societyRepositoryProvider = Provider<SocietyRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) {
    return SupabaseSocietyRepository(Supabase.instance.client);
  }
  return DemoSocietyRepository(memberships: ref.watch(demoMembershipsProvider));
});

/// The signed-in person's memberships; reloads after login and after
/// `ref.invalidate(membershipsProvider)`.
final membershipsProvider = FutureProvider<List<Membership>>((ref) async {
  if (ref.watch(authControllerProvider) is! SignedIn) return const [];
  final repo = ref.watch(societyRepositoryProvider);
  await repo.claimInvites();
  return repo.myMemberships();
});

/// The membership the person is using right now. Cleared on logout.
class ActiveMembership extends Notifier<Membership?> {
  @override
  Membership? build() {
    ref.listen(authControllerProvider, (_, next) {
      if (next is! SignedIn) state = null;
    });
    return null;
  }

  void select(Membership? membership) => state = membership;
}

final activeMembershipProvider = NotifierProvider<ActiveMembership, Membership?>(ActiveMembership.new);
