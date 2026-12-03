import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'arrears_section.dart';
import 'payments_section.dart';

final _headsProvider =
    FutureProvider.family<List<BillingHead>, String>((ref, s) => ref.watch(billingRepositoryProvider).heads(s));
final _accountsProvider =
    FutureProvider.family<List<Account>, String>((ref, s) => ref.watch(billingRepositoryProvider).accounts(s));
final _runsProvider =
    FutureProvider.family<List<InvoiceRun>, String>((ref, s) => ref.watch(billingRepositoryProvider).runs(s));
final _balancesProvider =
    FutureProvider.family<List<UnitBalance>, String>((ref, s) => ref.watch(billingRepositoryProvider).balances(s));

String _monthLabel(BuildContext context, DateTime d) =>
    DateFormat.yMMM(Localizations.localeOf(context).toLanguageTag()).format(d);

String _periodLabel(BuildContext context, InvoiceRun r) => r.months == 1
    ? _monthLabel(context, r.periodStart)
    : '${_monthLabel(context, r.periodStart)} – ${_monthLabel(context, r.periodEnd)}';

/// Billing heads, bill runs and dues for the committee (FR-BILL-01/02).
class BillingPage extends ConsumerWidget {
  const BillingPage({super.key, required this.societyId});
  final String societyId;

  void _refresh(WidgetRef ref) {
    ref.invalidate(defaultersProvider(societyId));
    ref.invalidate(collectionProvider(societyId));
    ref.invalidate(_headsProvider(societyId));
    ref.invalidate(_runsProvider(societyId));
    ref.invalidate(_balancesProvider(societyId));
  }

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() action) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      _refresh(ref);
    } on SocietyRepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final repo = ref.read(billingRepositoryProvider);
    final heads = ref.watch(_headsProvider(societyId)).value ?? const <BillingHead>[];
    final accounts = ref.watch(_accountsProvider(societyId)).value ?? const <Account>[];
    final runs = ref.watch(_runsProvider(societyId)).value ?? const <InvoiceRun>[];
    final balances = ref.watch(_balancesProvider(societyId)).value ?? const <UnitBalance>[];
    final accountName = {for (final a in accounts) a.id: '${a.code} ${a.name}'};
    final title = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);

    String rate(BillingHead h) => switch (h.method) {
          BillingMethod.fixed => t.headRateFixed(formatInr(h.ratePaise, showPaise: h.ratePaise % 100 != 0)),
          BillingMethod.perSqft => t.headRatePerSqft(formatInr(h.ratePaise, showPaise: true)),
          BillingMethod.nonOccupancy => t.headRatePercent(((h.rateBp ?? 0) / 100).toStringAsFixed((h.rateBp ?? 0) % 100 == 0 ? 0 : 2)),
        };

    return ListView(
      padding: const EdgeInsets.all(AanganSpace.xl),
      children: [
        Text(t.adminBilling, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AanganSpace.lg),

        // ---------------------------------------------------------- heads
        Row(children: [
          Expanded(child: Text(t.billingHeads, style: title)),
          TextButton.icon(
            key: const Key('add-head'),
            onPressed: () async {
              final head = await showDialog<BillingHead>(
                  context: context, builder: (_) => _HeadDialog(accounts: accounts.where((a) => a.canBeCredited).toList()));
              if (head != null && context.mounted) await _run(context, ref, () => repo.saveHead(societyId, head));
            },
            icon: const Icon(Icons.add),
            label: Text(t.addHead),
          ),
        ]),
        if (heads.isEmpty)
          Text(t.noHeads, style: const TextStyle(color: AanganColors.ink2))
        else
          Card(
            child: Column(children: [
              for (final h in heads)
                SwitchListTile(
                  key: Key('head-${h.name}'),
                  title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${rate(h)} · ${accountName[h.accountId] ?? ''}'),
                  value: h.active,
                  onChanged: (v) => _run(context, ref, () => repo.saveHead(societyId, h.copyWith(active: v))),
                ),
            ]),
          ),
        const SizedBox(height: AanganSpace.md),
        InterestCard(societyId: societyId),
        const SizedBox(height: AanganSpace.xl),

        // ---------------------------------------------------------- runs
        Row(children: [
          Expanded(child: Text(t.billsTitle, style: title)),
          FilledButton.icon(
            key: const Key('new-bill'),
            onPressed: heads.isEmpty
                ? null
                : () async {
                    final created = await showDialog<bool>(context: context, builder: (_) => _NewBillDialog(societyId: societyId));
                    if (created == true) _refresh(ref);
                  },
            icon: const Icon(Icons.receipt_long),
            label: Text(t.newBill),
          ),
        ]),
        const SizedBox(height: AanganSpace.sm),
        if (runs.isEmpty) Text(t.noBills, style: const TextStyle(color: AanganColors.ink2)),
        for (final r in runs)
          Card(
            key: Key('run-${r.periodStart.month}-${r.status}'),
            child: ListTile(
              title: Text(_periodLabel(context, r), style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text([
                r.status == 'draft' ? t.runDraft : t.runIssued,
                t.runSummary(r.invoiceCount, formatInr(r.totalPaise)),
                t.invoiceDue(DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(r.dueDate)),
              ].join(' · ')),
              trailing: r.status != 'draft'
                  ? const Icon(Icons.check_circle, color: AanganColors.success)
                  : Wrap(spacing: AanganSpace.sm, children: [
                      TextButton(
                        key: Key('cancel-run-${r.periodStart.month}'),
                        onPressed: () => _run(context, ref, () => repo.cancelRun(r.id)),
                        child: Text(t.cancel),
                      ),
                      FilledButton(
                        key: Key('issue-run-${r.periodStart.month}'),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              content: Text(t.issueConfirm(r.invoiceCount, formatInr(r.totalPaise))),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
                                FilledButton(
                                    key: const Key('confirm-issue'),
                                    onPressed: () => Navigator.pop(context, true),
                                    child: Text(t.issueBills)),
                              ],
                            ),
                          );
                          if (ok == true && context.mounted) await _run(context, ref, () => repo.issueRun(r.id));
                        },
                        child: Text(t.issueBills),
                      ),
                    ]),
            ),
          ),
        const SizedBox(height: AanganSpace.xl),

        // ---------------------------------------------------------- dues
        Row(children: [
          Expanded(child: Text(t.adminDues, style: title)),
          TextButton.icon(
            key: const Key('one-off'),
            onPressed: balances.isEmpty
                ? null
                : () async {
                    final done = await showDialog<bool>(
                      context: context,
                      builder: (_) => _OneOffDialog(flats: balances, accounts: accounts.where((a) => a.canBeCredited).toList()),
                    );
                    if (done == true) _refresh(ref);
                  },
            icon: const Icon(Icons.add),
            label: Text(t.oneOffCharge),
          ),
        ]),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [DataColumn(label: Text(t.colFlat)), DataColumn(label: Text(t.colBalance), numeric: true)],
              rows: [
                for (final b in balances)
                  DataRow(cells: [
                    DataCell(Text(b.unitLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(
                      b.balancePaise < 0 ? t.advanceAmount(formatInr(-b.balancePaise)) : formatInr(b.balancePaise),
                      key: Key('balance-${b.unitLabel}'),
                      style: TextStyle(color: b.balancePaise > 0 ? AanganColors.danger : AanganColors.success),
                    )),
                  ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: AanganSpace.xl),
        DefaultersSection(societyId: societyId),
        const SizedBox(height: AanganSpace.xl),
        PaymentsSection(societyId: societyId, flats: balances, onChanged: () => _refresh(ref)),
      ],
    );
  }
}

class _HeadDialog extends StatefulWidget {
  const _HeadDialog({required this.accounts});
  final List<Account> accounts;

  @override
  State<_HeadDialog> createState() => _HeadDialogState();
}

class _HeadDialogState extends State<_HeadDialog> {
  final _name = TextEditingController();
  final _rate = TextEditingController();
  BillingMethod _method = BillingMethod.perSqft;
  String? _account;
  String? _error;

  @override
  void initState() {
    super.initState();
    _account = widget.accounts.where((a) => a.code == '4100').firstOrNull?.id ?? widget.accounts.firstOrNull?.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    final t = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) return setState(() => _error = t.requiredField);
    int? paise;
    int? bp;
    if (_method == BillingMethod.nonOccupancy) {
      final pct = double.tryParse(_rate.text.trim());
      if (pct == null || pct < 0 || pct > 100) return setState(() => _error = t.issueInvalidAmount(_rate.text));
      bp = (pct * 100).round();
    } else {
      paise = rupeesToPaise(_rate.text);
      if (paise == null || paise <= 0) return setState(() => _error = t.issueInvalidAmount(_rate.text));
    }
    Navigator.pop(
      context,
      BillingHead(id: '', name: _name.text.trim(), method: _method, accountId: _account, ratePaise: paise ?? 0, rateBp: bp),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return AlertDialog(
      title: Text(t.addHead),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(key: const Key('head-name'), controller: _name, decoration: InputDecoration(labelText: t.colName)),
          gap,
          DropdownButtonFormField<BillingMethod>(
            key: const Key('head-method'),
            initialValue: _method,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.headMethod),
            items: [
              DropdownMenuItem(value: BillingMethod.perSqft, child: Text(t.methodPerSqft)),
              DropdownMenuItem(value: BillingMethod.fixed, child: Text(t.methodFixed)),
              DropdownMenuItem(value: BillingMethod.nonOccupancy, child: Text(t.methodNonOccupancy, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (m) => setState(() => _method = m ?? BillingMethod.fixed),
          ),
          gap,
          TextField(
            key: const Key('head-rate'),
            controller: _rate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: switch (_method) {
                BillingMethod.fixed => t.rateRupees,
                BillingMethod.perSqft => t.ratePerSqft,
                BillingMethod.nonOccupancy => t.ratePercent,
              },
            ),
          ),
          gap,
          DropdownButtonFormField<String>(
            key: const Key('head-account'),
            initialValue: _account,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.creditTo),
            items: [for (final a in widget.accounts) DropdownMenuItem(value: a.id, child: Text('${a.code} ${a.name}'))],
            onChanged: (v) => setState(() => _account = v),
          ),
          if (_error != null) Padding(
            padding: const EdgeInsets.only(top: AanganSpace.md),
            child: Text(_error!, style: const TextStyle(color: AanganColors.danger)),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(key: const Key('save-head'), onPressed: _save, child: Text(t.save)),
      ],
    );
  }
}

/// Choose the period, preview every flat's bill, save it as a draft.
class _NewBillDialog extends ConsumerStatefulWidget {
  const _NewBillDialog({required this.societyId});
  final String societyId;

  @override
  ConsumerState<_NewBillDialog> createState() => _NewBillDialogState();
}

class _NewBillDialogState extends ConsumerState<_NewBillDialog> {
  late final List<DateTime> _months = [
    for (var i = -1; i < 12; i++) DateTime(DateTime.now().year, DateTime.now().month + i),
  ];
  late DateTime _start = _months[1];
  int _period = 1;
  int _dueDay = 15;
  List<BillLine>? _preview;
  bool _busy = false;
  String? _error;

  Future<void> _loadPreview() async {
    setState(() => _busy = true);
    try {
      final lines = await ref.read(billingRepositoryProvider).preview(widget.societyId, _period, _start);
      setState(() => _preview = lines);
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    try {
      await ref.read(billingRepositoryProvider).createRun(widget.societyId,
          periodStart: _start, months: _period, dueDate: DateTime(_start.year, _start.month, _dueDay));
      if (mounted) Navigator.pop(context, true);
    } on SocietyRepositoryException catch (e) {
      setState(() {
        _error = e.message;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final preview = _preview;
    return AlertDialog(
      title: Text(preview == null ? t.newBill : t.previewTitle),
      content: SizedBox(
        width: 720,
        child: preview == null ? _form(t) : _previewTable(t, preview),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        if (preview == null)
          FilledButton(key: const Key('preview-bill'), onPressed: _busy ? null : _loadPreview, child: Text(t.previewBill))
        else
          FilledButton(key: const Key('create-draft'), onPressed: _busy ? null : _create, child: Text(t.createDraft)),
      ],
    );
  }

  Widget _form(AppLocalizations t) => Column(mainAxisSize: MainAxisSize.min, children: [
        DropdownButtonFormField<DateTime>(
          key: const Key('bill-start'),
          initialValue: _start,
          decoration: InputDecoration(labelText: t.firstMonth),
          items: [for (final m in _months) DropdownMenuItem(value: m, child: Text(_monthLabel(context, m)))],
          onChanged: (v) => setState(() => _start = v ?? _start),
        ),
        const SizedBox(height: AanganSpace.lg),
        DropdownButtonFormField<int>(
          key: const Key('bill-period'),
          initialValue: _period,
          decoration: InputDecoration(labelText: t.periodLabel),
          items: [for (final m in const [1, 3, 6, 12]) DropdownMenuItem(value: m, child: Text(t.monthsCount(m)))],
          onChanged: (v) => setState(() => _period = v ?? 1),
        ),
        const SizedBox(height: AanganSpace.lg),
        DropdownButtonFormField<int>(
          initialValue: _dueDay,
          decoration: InputDecoration(labelText: t.dueDate),
          items: [
            for (final d in const [5, 10, 15, 20, 28])
              DropdownMenuItem(value: d, child: Text(DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime(_start.year, _start.month, d)))),
          ],
          onChanged: (v) => setState(() => _dueDay = v ?? 15),
        ),
        if (_error != null)
          Padding(padding: const EdgeInsets.only(top: AanganSpace.md), child: Text(_error!, style: const TextStyle(color: AanganColors.danger))),
      ]);

  Widget _previewTable(AppLocalizations t, List<BillLine> lines) {
    final heads = <String>{for (final l in lines) l.headName}.toList();
    final flats = <String, Map<String, int?>>{};
    for (final l in lines) {
      flats.putIfAbsent(l.unitLabel, () => {})[l.headName] = l.amountPaise;
    }
    final missing = flats.values.where((m) => m.values.contains(null)).length;
    final total = lines.fold<int>(0, (s, l) => s + (l.amountPaise ?? 0));
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${_monthLabel(context, _start)} · ${t.monthsCount(_period)} · ${t.runSummary(flats.length, formatInr(total))}',
          key: const Key('preview-summary'), style: const TextStyle(fontWeight: FontWeight.w600)),
      if (missing > 0)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AanganSpace.sm),
          child: Text(t.missingArea(missing), key: const Key('missing-area'), style: const TextStyle(color: AanganColors.warning)),
        ),
      if (_error != null) Text(_error!, style: const TextStyle(color: AanganColors.danger)),
      Flexible(
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(t.colFlat)),
                for (final h in heads) DataColumn(label: Text(h), numeric: true),
                DataColumn(label: Text(t.colTotal), numeric: true),
              ],
              rows: [
                for (final e in flats.entries)
                  DataRow(cells: [
                    DataCell(Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                    for (final h in heads)
                      DataCell(Text(switch (e.value[h]) {
                        null when e.value.containsKey(h) => '—',
                        null => '',
                        final p => formatInr(p),
                      })),
                    DataCell(Text(formatInr(e.value.values.fold<int>(0, (s, v) => s + (v ?? 0))),
                        key: Key('preview-total-${e.key}'), style: const TextStyle(fontWeight: FontWeight.w700))),
                  ]),
              ],
            ),
          ),
        ),
      ),
    ]);
  }
}

class _OneOffDialog extends ConsumerStatefulWidget {
  const _OneOffDialog({required this.flats, required this.accounts});
  final List<UnitBalance> flats;
  final List<Account> accounts;

  @override
  ConsumerState<_OneOffDialog> createState() => _OneOffDialogState();
}

class _OneOffDialogState extends ConsumerState<_OneOffDialog> {
  final _description = TextEditingController();
  final _amount = TextEditingController();
  late String _unit = widget.flats.first.unitId;
  late String _accountCode =
      widget.accounts.where((a) => a.code == '4100').firstOrNull?.code ?? widget.accounts.first.code;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return AlertDialog(
      title: Text(t.oneOffCharge),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            key: const Key('oneoff-flat'),
            initialValue: _unit,
            decoration: InputDecoration(labelText: t.colFlat),
            items: [for (final f in widget.flats) DropdownMenuItem(value: f.unitId, child: Text(f.unitLabel))],
            onChanged: (v) => setState(() => _unit = v ?? _unit),
          ),
          gap,
          TextField(
              key: const Key('oneoff-description'),
              controller: _description,
              decoration: InputDecoration(labelText: t.chargeDescription)),
          gap,
          TextField(
            key: const Key('oneoff-amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: t.amountRupees),
          ),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _accountCode,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.creditTo),
            items: [for (final a in widget.accounts) DropdownMenuItem(value: a.code, child: Text('${a.code} ${a.name}'))],
            onChanged: (v) => setState(() => _accountCode = v ?? _accountCode),
          ),
          if (_error != null)
            Padding(padding: const EdgeInsets.only(top: AanganSpace.md), child: Text(_error!, style: const TextStyle(color: AanganColors.danger))),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(
          key: const Key('save-oneoff'),
          onPressed: () async {
            final paise = rupeesToPaise(_amount.text);
            if (paise == null || paise <= 0) return setState(() => _error = t.issueInvalidAmount(_amount.text));
            try {
              await ref.read(billingRepositoryProvider).oneOffInvoice(_unit,
                  description: _description.text,
                  amountPaise: paise,
                  accountCode: _accountCode,
                  dueDate: DateTime.now().add(const Duration(days: 15)));
              if (context.mounted) Navigator.pop(context, true);
            } on SocietyRepositoryException catch (e) {
              setState(() => _error = e.message);
            }
          },
          child: Text(t.save),
        ),
      ],
    );
  }
}
