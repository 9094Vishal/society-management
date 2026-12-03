import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final societyPaymentsProvider = FutureProvider.family<List<Payment>, String>(
    (ref, s) => ref.watch(paymentRepositoryProvider).societyPayments(s));
final _feesProvider =
    FutureProvider.family<FeeSettings, String>((ref, s) => ref.watch(paymentRepositoryProvider).feeSettings(s));
final _readyProvider = FutureProvider.family<bool, String>((ref, s) => ref.watch(paymentRepositoryProvider).onlineReady(s));

/// Payments received, the office's "record payment", and online fee settings
/// (FR-BILL-06/07).
class PaymentsSection extends ConsumerWidget {
  const PaymentsSection({super.key, required this.societyId, required this.flats, required this.onChanged});
  final String societyId;
  final List<UnitBalance> flats;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final payments = ref.watch(societyPaymentsProvider(societyId)).value ?? const <Payment>[];
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format;
    final title = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(t.paymentsTitle, style: title)),
        FilledButton.icon(
          key: const Key('record-payment'),
          onPressed: flats.isEmpty
              ? null
              : () async {
                  final receipt = await showDialog<String>(context: context, builder: (_) => _RecordDialog(flats: flats));
                  if (receipt == null || !context.mounted) return;
                  ref.invalidate(societyPaymentsProvider(societyId));
                  onChanged();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(t.paymentRecorded(receipt))));
                },
          icon: const Icon(Icons.add_card),
          label: Text(t.recordPayment),
        ),
      ]),
      const SizedBox(height: AanganSpace.sm),
      if (payments.isEmpty)
        Text(t.noPayments, style: const TextStyle(color: AanganColors.ink2))
      else
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(t.colFlat)),
                DataColumn(label: Text(t.receivedOn)),
                DataColumn(label: Text(t.headMethod)),
                DataColumn(label: Text(t.amountRupees), numeric: true),
                DataColumn(label: Text(t.colStatus)),
              ],
              rows: [
                for (final p in payments)
                  DataRow(cells: [
                    DataCell(Text(p.unitLabel ?? '', style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(date(p.receivedAt ?? p.createdAt))),
                    DataCell(Text([t.payMethodName(p.method), ?p.reference].join(' · '))),
                    DataCell(Text(formatInr(p.amountPaise))),
                    DataCell(Text(p.captured ? (p.receiptNumber ?? '') : t.payStatusName(p.status),
                        key: Key('payment-status-${p.unitLabel}-${p.amountPaise}'))),
                  ]),
              ],
            ),
          ),
        ),
      const SizedBox(height: AanganSpace.xl),
      _FeeSettingsCard(societyId: societyId),
    ]);
  }
}

class _FeeSettingsCard extends ConsumerWidget {
  const _FeeSettingsCard({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final fees = ref.watch(_feesProvider(societyId)).value;
    final ready = ref.watch(_readyProvider(societyId)).value;
    if (fees == null) return const SizedBox.shrink();

    Future<void> set(FeeSettings next) async {
      await ref.read(paymentRepositoryProvider).setFeeSettings(societyId, next);
      ref.invalidate(_feesProvider(societyId));
    }

    Widget choice(String label, Key key, int value, void Function(int) onChanged) => Row(children: [
          Expanded(child: Text(label)),
          DropdownButton<int>(
            key: key,
            value: value,
            items: [
              for (final bp in const [0, 100, 150, 200, 250])
                DropdownMenuItem(value: bp, child: Text(bp == 0 ? t.feeNone : t.percentValue((bp / 100).toStringAsFixed(bp % 100 == 0 ? 0 : 1)))),
            ],
            onChanged: (v) => v == null ? null : onChanged(v),
          ),
        ]);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.feeSettingsTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text(ready == true ? t.onlineStatusReady : t.onlineStatusNotReady,
              key: const Key('online-status'),
              style: TextStyle(color: ready == true ? AanganColors.success : AanganColors.warning)),
          Text(t.feeSettingsHelp, style: const TextStyle(color: AanganColors.ink2)),
          const SizedBox(height: AanganSpace.md),
          choice(t.cardFee, const Key('card-fee'), fees.cardBp, (v) => set(FeeSettings(cardBp: v, netbankingBp: fees.netbankingBp))),
          choice(t.netbankingFee, const Key('netbanking-fee'), fees.netbankingBp,
              (v) => set(FeeSettings(cardBp: fees.cardBp, netbankingBp: v))),
        ]),
      ),
    );
  }
}

class _RecordDialog extends ConsumerStatefulWidget {
  const _RecordDialog({required this.flats});
  final List<UnitBalance> flats;

  @override
  ConsumerState<_RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends ConsumerState<_RecordDialog> {
  late String _unit = widget.flats.first.unitId;
  PayMethod _method = PayMethod.cheque;
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  DateTime _on = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return AlertDialog(
      title: Text(t.recordPayment),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            key: const Key('record-flat'),
            initialValue: _unit,
            decoration: InputDecoration(labelText: t.colFlat),
            items: [for (final f in widget.flats) DropdownMenuItem(value: f.unitId, child: Text(f.unitLabel))],
            onChanged: (v) => setState(() => _unit = v ?? _unit),
          ),
          gap,
          SegmentedButton<PayMethod>(
            segments: [
              for (final m in const [PayMethod.cash, PayMethod.cheque, PayMethod.bankTransfer])
                ButtonSegment(value: m, label: Text(t.payMethodName(m))),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() => _method = s.single),
          ),
          gap,
          TextField(
            key: const Key('record-amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: t.amountRupees),
          ),
          if (_method != PayMethod.cash) ...[
            gap,
            TextField(key: const Key('record-reference'), controller: _reference, decoration: InputDecoration(labelText: t.referenceLabel)),
          ],
          gap,
          Row(children: [
            Expanded(child: Text('${t.receivedOn}: ${DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(_on)}')),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(
                    context: context,
                    initialDate: _on,
                    firstDate: DateTime.now().subtract(const Duration(days: 90)),
                    lastDate: DateTime.now());
                if (d != null) setState(() => _on = d);
              },
              child: const Icon(Icons.calendar_month),
            ),
          ]),
          if (_error != null) Text(_error!, style: const TextStyle(color: AanganColors.danger)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          key: const Key('save-payment'),
          onPressed: () async {
            final paise = rupeesToPaise(_amount.text);
            if (paise == null || paise <= 0) return setState(() => _error = t.issueInvalidAmount(_amount.text));
            try {
              final p = await ref.read(paymentRepositoryProvider).recordOffline(_unit,
                  amountPaise: paise,
                  method: _method,
                  reference: _method == PayMethod.cash ? null : _reference.text.trim(),
                  receivedOn: _on);
              if (context.mounted) Navigator.pop(context, p.receiptNumber);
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
