import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../import/unit_import.dart';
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
}

/// In-memory stand-in used when no backend is configured, so every screen
/// can be tried and tested. Follows the same rules as the database functions.
class DemoSocietyRepository implements SocietyRepository {
  DemoSocietyRepository({List<Membership> memberships = const []}) : _memberships = [...memberships];

  final List<Membership> _memberships;
  final Map<String, List<_DemoUnit>> _units = {};
  var _nextId = 1;

  String _id(String prefix) => '$prefix-${_nextId++}';

  @override
  Future<int> claimInvites() async => 0;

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
          ..ownerPhone = r.ownerPhone;
        invites++;
      }
      if (r.tenantPhone != null) {
        unit
          ..tenant = r.tenantName ?? r.tenantPhone
          ..tenantPhone = r.tenantPhone;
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
