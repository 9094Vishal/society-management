import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../models/billing.dart';
import '../models/visit.dart';
import 'society_repository.dart';

/// Billing for the committee and dues for residents (FR-BILL-01/02).
/// The arithmetic and the ledger postings happen in the database
/// (supabase/migrations/20270329000000_billing.sql).
abstract interface class BillingRepository {
  Future<List<Account>> accounts(String societyId);
  Future<List<BillingHead>> heads(String societyId);

  /// Creates when [BillingHead.id] is empty.
  Future<void> saveHead(String societyId, BillingHead head);

  /// Interest and late fees run up to [periodStart].
  Future<List<BillLine>> preview(String societyId, int months, DateTime periodStart);
  Future<List<InvoiceRun>> runs(String societyId);
  Future<InvoiceRun> createRun(String societyId, {required DateTime periodStart, required int months, required DateTime dueDate});
  Future<void> issueRun(String runId);
  Future<void> cancelRun(String runId);
  Future<void> oneOffInvoice(String unitId,
      {required String description, required int amountPaise, required String accountCode, required DateTime dueDate});
  Future<List<UnitBalance>> balances(String societyId);

  /// What the flat owes now (ledger balance).
  Future<int> unitBalance(String unitId);

  /// The flat's issued invoices with their lines, newest first.
  Future<List<Invoice>> invoices(String unitId);

  Future<InterestSettings> interestSettings(String societyId);
  Future<void> setInterestSettings(String societyId, InterestSettings settings);

  /// Flats with overdue bills, longest overdue first.
  Future<List<Defaulter>> defaulters(String societyId);

  /// The last 12 issued bill runs, newest first.
  Future<List<CollectionRun>> collection(String societyId);

  /// Queues a reminder to the flat now (at most one a day per flat).
  Future<void> remind(String unitId);
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SupabaseBillingRepository implements BillingRepository {
  SupabaseBillingRepository(this._db);
  final SupabaseClient _db;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    }
  }

  @override
  Future<List<Account>> accounts(String societyId) => _guard(() async =>
      (await _db.from('accounts').select().eq('society_id', societyId).order('code')).map(Account.fromJson).toList());

  @override
  Future<List<BillingHead>> heads(String societyId) => _guard(() async => (await _db
          .from('billing_heads')
          .select()
          .eq('society_id', societyId)
          .order('sort_order')
          .order('name'))
      .map(BillingHead.fromJson)
      .toList());

  @override
  Future<void> saveHead(String societyId, BillingHead head) => _guard(() async {
        final row = {...head.toJson(), 'society_id': societyId};
        if (head.id.isEmpty) {
          await _db.from('billing_heads').insert(row);
        } else {
          await _db.from('billing_heads').update(row).eq('id', head.id);
        }
      });

  @override
  Future<List<BillLine>> preview(String societyId, int months, DateTime periodStart) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('preview_invoice_run',
            params: {'p_society': societyId, 'p_months': months, 'p_period_start': _date(periodStart)});
        return rows.cast<Map<String, dynamic>>().map(BillLine.fromJson).toList();
      });

  @override
  Future<List<InvoiceRun>> runs(String societyId) => _guard(() async => (await _db
          .from('invoice_runs')
          .select()
          .eq('society_id', societyId)
          .neq('status', 'cancelled')
          .order('period_start', ascending: false))
      .map(InvoiceRun.fromJson)
      .toList());

  @override
  Future<InvoiceRun> createRun(String societyId,
          {required DateTime periodStart, required int months, required DateTime dueDate}) =>
      _guard(() async => InvoiceRun.fromJson(await _db.rpc<Map<String, dynamic>>('create_invoice_run', params: {
            'p_society': societyId,
            'p_period_start': _date(periodStart),
            'p_months': months,
            'p_due_date': _date(dueDate),
          })));

  @override
  Future<void> issueRun(String runId) => _guard(() => _db.rpc<void>('issue_invoice_run', params: {'p_run': runId}));

  @override
  Future<void> cancelRun(String runId) => _guard(() => _db.rpc<void>('cancel_invoice_run', params: {'p_run': runId}));

  @override
  Future<void> oneOffInvoice(String unitId,
          {required String description, required int amountPaise, required String accountCode, required DateTime dueDate}) =>
      _guard(() => _db.rpc<void>('create_one_off_invoice', params: {
            'p_unit': unitId,
            'p_description': description,
            'p_amount_paise': amountPaise,
            'p_account_code': accountCode,
            'p_due_date': _date(dueDate),
          }));

  @override
  Future<List<UnitBalance>> balances(String societyId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('society_balances', params: {'p_society': societyId});
        return [
          for (final r in rows.cast<Map<String, dynamic>>())
            UnitBalance(
                unitId: r['unit_id'] as String,
                unitLabel: r['unit_label'] as String,
                balancePaise: (r['balance_paise'] as num).toInt()),
        ];
      });

  @override
  Future<int> unitBalance(String unitId) =>
      _guard(() async => ((await _db.rpc<num>('unit_balance', params: {'p_unit': unitId}))).toInt());

  @override
  Future<List<Invoice>> invoices(String unitId) => _guard(() async => (await _db
          .from('invoices')
          .select('*, invoice_lines(description, amount_paise)')
          .eq('unit_id', unitId)
          .neq('status', 'draft')
          .order('issue_date', ascending: false))
      .map(Invoice.fromJson)
      .toList());

  @override
  Future<InterestSettings> interestSettings(String societyId) => _guard(() async {
        final r = await _db
            .from('societies')
            .select('interest_rate_bp, interest_grace_days, late_fee_paise')
            .eq('id', societyId)
            .single();
        return InterestSettings(
          rateBp: r['interest_rate_bp'] as int,
          graceDays: r['interest_grace_days'] as int,
          lateFeePaise: (r['late_fee_paise'] as num).toInt(),
        );
      });

  @override
  Future<void> setInterestSettings(String societyId, InterestSettings s) => _guard(() => _db.from('societies').update({
        'interest_rate_bp': s.rateBp,
        'interest_grace_days': s.graceDays,
        'late_fee_paise': s.lateFeePaise,
      }).eq('id', societyId));

  @override
  Future<List<Defaulter>> defaulters(String societyId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('society_defaulters', params: {'p_society': societyId});
        return [
          for (final r in rows.cast<Map<String, dynamic>>())
            Defaulter(
              unitId: r['unit_id'] as String,
              unitLabel: r['unit_label'] as String,
              overduePaise: (r['overdue_paise'] as num).toInt(),
              oldestDue: DateTime.parse(r['oldest_due'] as String),
              daysOverdue: (r['days_overdue'] as num).toInt(),
              overdueBills: (r['overdue_bills'] as num).toInt(),
              lastReminded: r['last_reminded'] == null ? null : DateTime.parse(r['last_reminded'] as String).toLocal(),
            ),
        ];
      });

  @override
  Future<List<CollectionRun>> collection(String societyId) => _guard(() async {
        final rows = await _db.rpc<List<dynamic>>('society_collection', params: {'p_society': societyId});
        return [
          for (final r in rows.cast<Map<String, dynamic>>())
            CollectionRun(
              periodStart: DateTime.parse(r['period_start'] as String),
              months: (r['months'] as num).toInt(),
              billedPaise: (r['billed_paise'] as num).toInt(),
              collectedPaise: (r['collected_paise'] as num).toInt(),
            ),
        ];
      });

  @override
  Future<void> remind(String unitId) => _guard(() => _db.rpc<void>('queue_manual_reminder', params: {'p_unit': unitId}));
}

/// A flat as the demo billing sees it.
class DemoBillingUnit {
  const DemoBillingUnit({required this.id, required this.label, this.areaSqft, this.tenanted = false});
  final String id;
  final String label;
  final double? areaSqft;
  final bool tenanted;
}

/// In-memory billing for demo mode and tests, following the same rules.
class DemoBillingRepository implements BillingRepository {
  DemoBillingRepository({List<DemoBillingUnit> Function()? units, this.stateCode = 'MH'})
      : _units = units ?? (() => defaultUnits) {
    // A sample bill for the demo resident (A-101), so the Dues tab has something to show.
    _invoices['demo-unit'] = [
      Invoice(
        id: 'demo-invoice-1',
        number: 'INV/2026-27/0001',
        periodStart: DateTime(2026, 12),
        periodEnd: DateTime(2026, 12, 31),
        issueDate: DateTime(2026, 12),
        dueDate: DateTime(2026, 12, 15),
        totalPaise: 345000,
        status: 'issued',
        lines: const [
          InvoiceLine(description: 'Maintenance', amountPaise: 295000),
          InvoiceLine(description: 'Sinking fund', amountPaise: 50000),
        ],
      ),
    ];
    _balance['demo-unit'] = 345000;
  }

  static const defaultUnits = [
    DemoBillingUnit(id: 'demo-unit', label: 'A-101', areaSqft: 850, tenanted: true),
    DemoBillingUnit(id: 'demo-unit-102', label: 'A-102', areaSqft: 900),
  ];

  final List<DemoBillingUnit> Function() _units;
  final String stateCode;

  static const demoAccounts = [
    Account(id: 'acc-1200', code: '1200', name: 'Members receivable', type: 'asset'),
    Account(id: 'acc-3100', code: '3100', name: 'Sinking fund', type: 'liability'),
    Account(id: 'acc-3200', code: '3200', name: 'Repair fund', type: 'liability'),
    Account(id: 'acc-4100', code: '4100', name: 'Maintenance income', type: 'income'),
    Account(id: 'acc-4200', code: '4200', name: 'Interest on arrears', type: 'income'),
  ];

  final List<BillingHead> _heads = [];
  final List<InvoiceRun> _runs = [];
  final Map<String, List<Invoice>> _drafts = {}; // run id -> invoices with a unit id in [number]
  final Map<String, List<Invoice>> _invoices = {};
  final Map<String, int> _balance = {};
  var _counter = 0;

  @override
  Future<List<Account>> accounts(String societyId) async => demoAccounts;

  @override
  Future<List<BillingHead>> heads(String societyId) async => List.of(_heads)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<void> saveHead(String societyId, BillingHead head) async {
    if (head.accountId == null) throw const SocietyRepositoryException('choose the account this head is credited to');
    if (head.method == BillingMethod.nonOccupancy && stateCode == 'MH' && (head.rateBp ?? 0) > 1000) {
      throw const SocietyRepositoryException('Maharashtra caps non-occupancy charges at 10% of service charges');
    }
    final i = _heads.indexWhere((h) => h.id == head.id && head.id.isNotEmpty);
    if (i >= 0) {
      _heads[i] = head;
    } else {
      _heads.add(BillingHead(
        id: newUuid(),
        name: head.name,
        method: head.method,
        accountId: head.accountId,
        ratePaise: head.ratePaise,
        rateBp: head.rateBp,
        active: head.active,
        sortOrder: _heads.length + 1,
      ));
    }
  }

  /// The demo leaves interest out of previews; the database computes it
  /// (compute_arrears) and the database tests cover it.
  @override
  Future<List<BillLine>> preview(String societyId, int months, DateTime periodStart) async {
    final lines = <BillLine>[];
    final active = _heads.where((h) => h.active).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (final u in _units()) {
      num service = 0;
      for (final h in active.where((h) => h.method != BillingMethod.nonOccupancy)) {
        final monthly = h.method == BillingMethod.fixed ? h.ratePaise : (u.areaSqft == null ? null : h.ratePaise * u.areaSqft!);
        if (monthly != null) service += monthly;
        if (monthly != null && monthly <= 0) continue;
        lines.add(BillLine(
            unitId: u.id,
            unitLabel: u.label,
            headId: h.id,
            headName: h.name,
            amountPaise: monthly == null ? null : roundToRupee(monthly, months)));
      }
      if (u.tenanted) {
        for (final h in active.where((h) => h.method == BillingMethod.nonOccupancy)) {
          final monthly = service * (h.rateBp ?? 0) / 10000;
          if (monthly > 0) {
            lines.add(BillLine(
                unitId: u.id, unitLabel: u.label, headId: h.id, headName: h.name, amountPaise: roundToRupee(monthly, months)));
          }
        }
      }
    }
    return lines;
  }

  @override
  Future<List<InvoiceRun>> runs(String societyId) async =>
      _runs.where((r) => r.status != 'cancelled').toList()..sort((a, b) => b.periodStart.compareTo(a.periodStart));

  @override
  Future<InvoiceRun> createRun(String societyId,
      {required DateTime periodStart, required int months, required DateTime dueDate}) async {
    final end = DateTime(periodStart.year, periodStart.month + months);
    final clash = _runs.any((r) =>
        r.status != 'cancelled' &&
        r.periodStart.isBefore(end) &&
        DateTime(r.periodStart.year, r.periodStart.month + r.months).isAfter(periodStart));
    if (clash) throw const SocietyRepositoryException('there is already a bill for part of this period');
    final lines = (await preview(societyId, months, periodStart)).where((l) => l.amountPaise != null).toList();
    if (lines.isEmpty) throw const SocietyRepositoryException('nothing to bill: add billing heads and flats first');
    final id = newUuid();
    final byUnit = <String, List<BillLine>>{};
    for (final l in lines) {
      byUnit.putIfAbsent(l.unitId, () => []).add(l);
    }
    _drafts[id] = [
      for (final e in byUnit.entries)
        Invoice(
          id: newUuid(),
          number: e.key, // unit id until issued
          periodStart: periodStart,
          periodEnd: DateTime(periodStart.year, periodStart.month + months, 0),
          issueDate: DateTime.now(),
          dueDate: dueDate,
          totalPaise: e.value.fold(0, (s, l) => s + l.amountPaise!),
          status: 'draft',
          lines: [for (final l in e.value) InvoiceLine(description: l.headName, amountPaise: l.amountPaise!)],
        ),
    ];
    final run = InvoiceRun(
      id: id,
      periodStart: periodStart,
      months: months,
      dueDate: dueDate,
      status: 'draft',
      invoiceCount: byUnit.length,
      totalPaise: lines.fold(0, (s, l) => s + l.amountPaise!),
    );
    _runs.add(run);
    return run;
  }

  InvoiceRun _withStatus(InvoiceRun r, String status) => InvoiceRun(
      id: r.id,
      periodStart: r.periodStart,
      months: r.months,
      dueDate: r.dueDate,
      status: status,
      invoiceCount: r.invoiceCount,
      totalPaise: r.totalPaise);

  String _nextNumber() => 'INV/2026-27/${(++_counter).toString().padLeft(4, '0')}';

  @override
  Future<void> issueRun(String runId) async {
    final i = _runs.indexWhere((r) => r.id == runId);
    if (i < 0) throw const SocietyRepositoryException('invoice run not found');
    if (_runs[i].status != 'draft') throw SocietyRepositoryException('this run is already ${_runs[i].status}');
    final labels = {for (final u in _units()) u.id: u.label};
    final drafts = _drafts.remove(runId)!..sort((a, b) => (labels[a.number] ?? '').compareTo(labels[b.number] ?? ''));
    for (final d in drafts) {
      final unitId = d.number;
      _invoices.putIfAbsent(unitId, () => []).insert(
          0,
          Invoice(
            id: d.id,
            number: _nextNumber(),
            periodStart: d.periodStart,
            periodEnd: d.periodEnd,
            issueDate: DateTime.now(),
            dueDate: d.dueDate,
            totalPaise: d.totalPaise,
            status: 'issued',
            lines: d.lines,
          ));
      _balance[unitId] = (_balance[unitId] ?? 0) + d.totalPaise;
    }
    _runs[i] = _withStatus(_runs[i], 'issued');
  }

  @override
  Future<void> cancelRun(String runId) async {
    final i = _runs.indexWhere((r) => r.id == runId);
    if (i < 0) throw const SocietyRepositoryException('invoice run not found');
    if (_runs[i].status != 'draft') throw const SocietyRepositoryException('issued bills cannot be cancelled; use a credit note');
    _drafts.remove(runId);
    _runs[i] = _withStatus(_runs[i], 'cancelled');
  }

  @override
  Future<void> oneOffInvoice(String unitId,
      {required String description, required int amountPaise, required String accountCode, required DateTime dueDate}) async {
    if (amountPaise <= 0) throw const SocietyRepositoryException('amount must be more than 0');
    if (description.trim().isEmpty) throw const SocietyRepositoryException('describe the charge');
    final now = DateTime.now();
    _invoices.putIfAbsent(unitId, () => []).insert(
        0,
        Invoice(
          id: newUuid(),
          number: _nextNumber(),
          periodStart: now,
          periodEnd: now,
          issueDate: now,
          dueDate: dueDate,
          totalPaise: amountPaise,
          status: 'issued',
          lines: [InvoiceLine(description: description.trim(), amountPaise: amountPaise)],
        ));
    _balance[unitId] = (_balance[unitId] ?? 0) + amountPaise;
  }

  @override
  Future<List<UnitBalance>> balances(String societyId) async =>
      [for (final u in _units()) UnitBalance(unitId: u.id, unitLabel: u.label, balancePaise: _balance[u.id] ?? 0)];

  @override
  Future<int> unitBalance(String unitId) async => _balance[unitId] ?? 0;

  @override
  Future<List<Invoice>> invoices(String unitId) async => List.of(_invoices[unitId] ?? const []);

  String? labelOf(String unitId) => _units().where((u) => u.id == unitId).firstOrNull?.label;

  /// A captured payment: lower the dues and settle the oldest bills first,
  /// like apply_credits in the database.
  void applyDemoPayment(String unitId, int amountPaise) {
    _balance[unitId] = (_balance[unitId] ?? 0) - amountPaise;
    var left = amountPaise + (_credit[unitId] ?? 0);
    final list = _invoices[unitId] ?? [];
    for (var i = list.length - 1; i >= 0 && left > 0; i--) {
      final inv = list[i];
      if (inv.status == 'paid') continue;
      final owed = inv.totalPaise - (_paid[inv.id] ?? 0);
      final take = left < owed ? left : owed;
      _paid[inv.id] = (_paid[inv.id] ?? 0) + take;
      left -= take;
      list[i] = Invoice(
        id: inv.id,
        number: inv.number,
        periodStart: inv.periodStart,
        periodEnd: inv.periodEnd,
        issueDate: inv.issueDate,
        dueDate: inv.dueDate,
        totalPaise: inv.totalPaise,
        status: _paid[inv.id]! >= inv.totalPaise ? 'paid' : 'partially_paid',
        lines: inv.lines,
      );
    }
    _credit[unitId] = left;
  }

  final Map<String, int> _paid = {};
  final Map<String, int> _credit = {};

  InterestSettings _interest = const InterestSettings();
  final Map<String, DateTime> _reminded = {};

  /// For tests: what "today" is when working out who is overdue.
  DateTime Function() today = DateTime.now;

  @override
  Future<InterestSettings> interestSettings(String societyId) async => _interest;

  @override
  Future<void> setInterestSettings(String societyId, InterestSettings s) async {
    if (stateCode == 'MH' && s.rateBp > 1200) {
      throw const SocietyRepositoryException('Maharashtra caps interest on arrears at 12% a year (simple)');
    }
    if (s.rateBp > 1800) throw const SocietyRepositoryException('interest above 18% a year is not allowed');
    _interest = s;
  }

  @override
  Future<List<Defaulter>> defaulters(String societyId) async {
    final now = today();
    final list = <Defaulter>[];
    for (final u in _units()) {
      final overdue = [
        for (final i in _invoices[u.id] ?? const <Invoice>[])
          if (i.status != 'paid' && i.dueDate.isBefore(DateTime(now.year, now.month, now.day))) i,
      ];
      if (overdue.isEmpty) continue;
      final oldest = overdue.map((i) => i.dueDate).reduce((a, b) => a.isBefore(b) ? a : b);
      list.add(Defaulter(
        unitId: u.id,
        unitLabel: u.label,
        overduePaise: overdue.fold(0, (s, i) => s + i.totalPaise - (_paid[i.id] ?? 0)),
        oldestDue: oldest,
        daysOverdue: DateTime(now.year, now.month, now.day).difference(oldest).inDays,
        overdueBills: overdue.length,
        lastReminded: _reminded[u.id],
      ));
    }
    return list..sort((a, b) => b.daysOverdue.compareTo(a.daysOverdue));
  }

  @override
  Future<List<CollectionRun>> collection(String societyId) async => [
        for (final r in _runs.where((r) => r.status == 'issued').toList()..sort((a, b) => b.periodStart.compareTo(a.periodStart)))
          CollectionRun(
            periodStart: r.periodStart,
            months: r.months,
            billedPaise: r.totalPaise,
            collectedPaise: [
              for (final list in _invoices.values)
                for (final i in list)
                  if (i.periodStart == r.periodStart && i.periodEnd == r.periodEnd) _paid[i.id] ?? 0,
            ].fold(0, (a, b) => a + b),
          ),
      ];

  @override
  Future<void> remind(String unitId) async {
    final last = _reminded[unitId];
    if (last != null && DateTime.now().difference(last) < const Duration(hours: 24)) {
      throw const SocietyRepositoryException('this flat was reminded in the last 24 hours');
    }
    _reminded[unitId] = DateTime.now();
  }
}

final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) return SupabaseBillingRepository(Supabase.instance.client);
  // Demo: bill the flats imported in the admin demo, or sample flats.
  final society = ref.watch(societyRepositoryProvider);
  return DemoBillingRepository(units: () {
    final imported = society is DemoSocietyRepository ? society.billingUnits() : const <DemoBillingUnit>[];
    return imported.isEmpty ? DemoBillingRepository.defaultUnits : imported;
  });
});
