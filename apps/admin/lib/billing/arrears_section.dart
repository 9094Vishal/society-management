import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final defaultersProvider =
    FutureProvider.family<List<Defaulter>, String>((ref, s) => ref.watch(billingRepositoryProvider).defaulters(s));
final collectionProvider =
    FutureProvider.family<List<CollectionRun>, String>((ref, s) => ref.watch(billingRepositoryProvider).collection(s));
final _interestProvider =
    FutureProvider.family<InterestSettings, String>((ref, s) => ref.watch(billingRepositoryProvider).interestSettings(s));

/// Interest and late-fee rules (FR-BILL-03).
class InterestCard extends ConsumerStatefulWidget {
  const InterestCard({super.key, required this.societyId});
  final String societyId;

  @override
  ConsumerState<InterestCard> createState() => _InterestCardState();
}

class _InterestCardState extends ConsumerState<InterestCard> {
  final _lateFee = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _lateFee.dispose();
    super.dispose();
  }

  Future<void> _save(InterestSettings next) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(billingRepositoryProvider).setInterestSettings(widget.societyId, next);
      ref.invalidate(_interestProvider(widget.societyId));
    } on SocietyRepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(_interestProvider(widget.societyId)).value;
    if (s == null) return const SizedBox.shrink();
    if (!_filled) {
      _lateFee.text = s.lateFeePaise == 0 ? '' : (s.lateFeePaise / 100).toStringAsFixed(0);
      _filled = true;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.interestTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text(t.interestHelp, style: const TextStyle(color: AanganColors.ink2)),
          const SizedBox(height: AanganSpace.md),
          Row(children: [
            Expanded(child: Text(t.interestRate)),
            DropdownButton<int>(
              key: const Key('interest-rate'),
              value: s.rateBp,
              items: [
                for (final bp in const [0, 600, 900, 1200, 1500, 1800])
                  DropdownMenuItem(value: bp, child: Text(bp == 0 ? t.feeNone : t.percentValue('${bp ~/ 100}'))),
              ],
              onChanged: (v) => v == null ? null : _save(InterestSettings(rateBp: v, graceDays: s.graceDays, lateFeePaise: s.lateFeePaise)),
            ),
          ]),
          Row(children: [
            Expanded(child: Text(t.graceDays)),
            DropdownButton<int>(
              key: const Key('grace-days'),
              value: s.graceDays,
              items: [for (final d in const [0, 7, 15, 30]) DropdownMenuItem(value: d, child: Text(t.daysCount(d)))],
              onChanged: (v) => v == null ? null : _save(InterestSettings(rateBp: s.rateBp, graceDays: v, lateFeePaise: s.lateFeePaise)),
            ),
          ]),
          Row(children: [
            Expanded(child: Text(t.lateFee)),
            SizedBox(
              width: 120,
              child: TextField(
                key: const Key('late-fee'),
                controller: _lateFee,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: '₹ ', isDense: true),
                onSubmitted: (v) => _save(InterestSettings(
                    rateBp: s.rateBp, graceDays: s.graceDays, lateFeePaise: v.trim().isEmpty ? 0 : (rupeesToPaise(v) ?? 0))),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Flats with overdue bills, with a reminder button (FR-BILL-08).
class DefaultersSection extends ConsumerWidget {
  const DefaultersSection({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(defaultersProvider(societyId)).value ?? const <Defaulter>[];
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t.defaultersTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: AanganSpace.sm),
      if (list.isEmpty)
        Text(t.noDefaulters, style: const TextStyle(color: AanganColors.ink2))
      else
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(t.colFlat)),
                DataColumn(label: Text(t.colOverdue), numeric: true),
                DataColumn(label: Text(t.colOldestDue)),
                DataColumn(label: Text(t.colDays), numeric: true),
                DataColumn(label: Text(t.colReminded)),
                const DataColumn(label: SizedBox.shrink()),
              ],
              rows: [
                for (final d in list)
                  DataRow(cells: [
                    DataCell(Text(d.unitLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(formatInr(d.overduePaise), style: const TextStyle(color: AanganColors.danger))),
                    DataCell(Text(date(d.oldestDue))),
                    DataCell(Text('${d.daysOverdue}', key: Key('days-${d.unitLabel}'))),
                    DataCell(Text(d.lastReminded == null ? '' : date(d.lastReminded!))),
                    DataCell(TextButton.icon(
                      key: Key('remind-${d.unitLabel}'),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref.read(billingRepositoryProvider).remind(d.unitId);
                          ref.invalidate(defaultersProvider(societyId));
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(t.reminderQueued)));
                        } on SocietyRepositoryException catch (e) {
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
                        }
                      },
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(t.remind),
                    )),
                  ]),
              ],
            ),
          ),
        ),
    ]);
  }
}

/// Committee dashboard tiles (FR-PORT-01), from real billing data.
class DuesTiles extends ConsumerWidget {
  const DuesTiles({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final runs = ref.watch(collectionProvider(societyId)).value ?? const <CollectionRun>[];
    final defaulters = ref.watch(defaultersProvider(societyId)).value ?? const <Defaulter>[];
    final tiles = [
      (t.kpiCollection, runs.isEmpty ? '—' : '${(runs.first.rate * 100).round()}%', const Key('kpi-collection')),
      (t.kpiOutstanding, formatInr(defaulters.fold(0, (s, d) => s + d.overduePaise)), const Key('kpi-outstanding')),
      (t.kpiDefaulters, '${defaulters.length}', const Key('kpi-defaulters')),
    ];
    return Wrap(spacing: AanganSpace.lg, runSpacing: AanganSpace.lg, children: [
      for (final (label, value, key) in tiles)
        SizedBox(
          width: 260,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AanganSpace.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(color: AanganColors.ink2)),
                const SizedBox(height: AanganSpace.sm),
                Text(value, key: key, style: Theme.of(context).textTheme.headlineMedium),
              ]),
            ),
          ),
        ),
    ]);
  }
}
