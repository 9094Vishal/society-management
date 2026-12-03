/// Billing (FR-BILL-01/02). All money is whole paise.
library;

enum BillingMethod {
  fixed,
  perSqft,
  nonOccupancy;

  String get dbName => switch (this) {
        fixed => 'fixed',
        perSqft => 'per_sqft',
        nonOccupancy => 'non_occupancy',
      };
  static BillingMethod parse(String s) => BillingMethod.values.firstWhere((m) => m.dbName == s);
}

class Account {
  const Account({required this.id, required this.code, required this.name, required this.type});

  factory Account.fromJson(Map<String, dynamic> j) =>
      Account(id: j['id'] as String, code: j['code'] as String, name: j['name'] as String, type: j['type'] as String);

  final String id;
  final String code;
  final String name;

  /// asset, liability, equity, income, expense.
  final String type;

  /// Accounts a charge can be credited to: income, or a fund (liability).
  bool get canBeCredited => type == 'income' || type == 'liability';
}

class BillingHead {
  const BillingHead({
    required this.id,
    required this.name,
    required this.method,
    required this.accountId,
    this.ratePaise = 0,
    this.rateBp,
    this.active = true,
    this.sortOrder = 0,
  });

  factory BillingHead.fromJson(Map<String, dynamic> j) => BillingHead(
        id: j['id'] as String,
        name: j['name'] as String,
        method: BillingMethod.parse(j['method'] as String),
        accountId: j['income_account_id'] as String?,
        ratePaise: (j['rate_paise'] as num?)?.toInt() ?? 0,
        rateBp: (j['rate_bp'] as num?)?.toInt(),
        active: j['active'] as bool? ?? true,
        sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'method': method.dbName,
        'rate_paise': ratePaise,
        'rate_bp': method == BillingMethod.nonOccupancy ? rateBp : null,
        'income_account_id': accountId,
        'active': active,
        'sort_order': sortOrder,
      };

  /// Empty for a head not yet saved.
  final String id;
  final String name;
  final BillingMethod method;
  final String? accountId;

  /// Per month: per flat (fixed) or per sq ft (perSqft).
  final int ratePaise;

  /// Non-occupancy only: basis points of service charges (1000 = 10%).
  final int? rateBp;
  final bool active;
  final int sortOrder;

  BillingHead copyWith({bool? active}) => BillingHead(
        id: id,
        name: name,
        method: method,
        accountId: accountId,
        ratePaise: ratePaise,
        rateBp: rateBp,
        active: active ?? this.active,
        sortOrder: sortOrder,
      );
}

/// One line of a bill preview. [amountPaise] is null when a per-sq-ft head
/// meets a flat with no carpet area (skipped, and shown to the committee).
class BillLine {
  const BillLine({required this.unitId, required this.unitLabel, required this.headName, this.headId, this.amountPaise});

  factory BillLine.fromJson(Map<String, dynamic> j) => BillLine(
        unitId: j['unit_id'] as String,
        unitLabel: j['unit_label'] as String,
        headId: j['head_id'] as String?,
        headName: j['head_name'] as String,
        amountPaise: (j['amount_paise'] as num?)?.toInt(),
      );

  final String unitId;
  final String unitLabel;
  /// Null for interest and late-fee lines.
  final String? headId;
  final String headName;
  final int? amountPaise;
}

class InvoiceRun {
  const InvoiceRun({
    required this.id,
    required this.periodStart,
    required this.months,
    required this.dueDate,
    required this.status,
    this.invoiceCount = 0,
    this.totalPaise = 0,
  });

  factory InvoiceRun.fromJson(Map<String, dynamic> j) => InvoiceRun(
        id: j['id'] as String,
        periodStart: DateTime.parse(j['period_start'] as String),
        months: (j['months'] as num).toInt(),
        dueDate: DateTime.parse(j['due_date'] as String),
        status: j['status'] as String,
        invoiceCount: (j['invoice_count'] as num?)?.toInt() ?? 0,
        totalPaise: (j['total_paise'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final DateTime periodStart;
  final int months;
  final DateTime dueDate;

  /// draft, issued or cancelled.
  final String status;
  final int invoiceCount;
  final int totalPaise;

  DateTime get periodEnd => DateTime(periodStart.year, periodStart.month + months, 0);
}

class InvoiceLine {
  const InvoiceLine({required this.description, required this.amountPaise});
  final String description;
  final int amountPaise;
}

class Invoice {
  const Invoice({
    required this.id,
    required this.number,
    required this.periodStart,
    required this.periodEnd,
    required this.issueDate,
    required this.dueDate,
    required this.totalPaise,
    required this.status,
    this.lines = const [],
  });

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
        id: j['id'] as String,
        number: j['number'] as String,
        periodStart: DateTime.parse(j['period_start'] as String),
        periodEnd: DateTime.parse(j['period_end'] as String),
        issueDate: DateTime.parse(j['issue_date'] as String),
        dueDate: DateTime.parse(j['due_date'] as String),
        totalPaise: (j['total_paise'] as num).toInt(),
        status: j['status'] as String,
        lines: [
          for (final l in (j['invoice_lines'] as List? ?? const []))
            InvoiceLine(description: l['description'] as String, amountPaise: (l['amount_paise'] as num).toInt()),
        ],
      );

  final String id;
  final String number;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime issueDate;
  final DateTime dueDate;
  final int totalPaise;
  final String status;
  final List<InvoiceLine> lines;
}

class UnitBalance {
  const UnitBalance({required this.unitId, required this.unitLabel, required this.balancePaise});
  final String unitId;
  final String unitLabel;

  /// Positive: the flat owes. Negative: paid in advance.
  final int balancePaise;
}

/// Same rule as `compute_bills` in the database, for the demo and for
/// showing totals: monthly amount x months, rounded to the rupee.
int roundToRupee(num monthlyPaise, int months) => ((monthlyPaise * months) / 100).round() * 100;

/// Interest and late fees (FR-BILL-03). Maharashtra caps the rate at 12%.
class InterestSettings {
  const InterestSettings({this.rateBp = 0, this.graceDays = 0, this.lateFeePaise = 0});
  final int rateBp;
  final int graceDays;
  final int lateFeePaise;
}

/// A flat with bills past their due date (FR-BILL-08).
class Defaulter {
  const Defaulter({
    required this.unitId,
    required this.unitLabel,
    required this.overduePaise,
    required this.oldestDue,
    required this.daysOverdue,
    required this.overdueBills,
    this.lastReminded,
  });

  final String unitId;
  final String unitLabel;
  final int overduePaise;
  final DateTime oldestDue;
  final int daysOverdue;
  final int overdueBills;
  final DateTime? lastReminded;
}

/// Billed and collected for one issued bill run.
class CollectionRun {
  const CollectionRun({required this.periodStart, required this.months, required this.billedPaise, required this.collectedPaise});
  final DateTime periodStart;
  final int months;
  final int billedPaise;
  final int collectedPaise;

  /// 0..1
  double get rate => billedPaise == 0 ? 0 : collectedPaise / billedPaise;
}
