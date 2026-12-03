import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'dues.dart';

final _readyProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, society) => ref.watch(paymentRepositoryProvider).onlineReady(society));
final _feesProvider = FutureProvider.autoDispose
    .family<FeeSettings, String>((ref, society) => ref.watch(paymentRepositoryProvider).feeSettings(society));
final unitPaymentsProvider = FutureProvider.autoDispose
    .family<List<Payment>, String>((ref, unit) => ref.watch(paymentRepositoryProvider).unitPayments(unit));

/// Pay dues online (FR-BILL-04, FR-BILL-07, FR-BILL-09). The resident pays on
/// the aggregator's page into the society's own account; this screen shows
/// the fee first, then waits for the confirmation and shows the receipt.
class PayScreen extends ConsumerStatefulWidget {
  const PayScreen({super.key, required this.unitId, required this.societyId, required this.duePaise});
  final String unitId;
  final String societyId;
  final int duePaise;

  @override
  ConsumerState<PayScreen> createState() => _PayScreenState();
}

class _PayScreenState extends ConsumerState<PayScreen> {
  late final _amount = TextEditingController(text: widget.duePaise > 0 ? (widget.duePaise / 100).toStringAsFixed(0) : '');
  PayMethod _method = PayMethod.upi;
  PaymentStart? _started;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final t = AppLocalizations.of(context);
    final paise = rupeesToPaise(_amount.text);
    if (paise == null || paise < 100) return setState(() => _error = t.issueInvalidAmount(_amount.text));
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final start = await ref.read(paymentRepositoryProvider).startPayment(widget.unitId, amountPaise: paise, method: _method);
      setState(() => _started = start);
      if (start.url != null) await ref.read(paymentLauncherProvider).open(start.url!);
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _finish() {
    ref.invalidate(unitBalanceProvider(widget.unitId));
    ref.invalidate(unitInvoicesProvider(widget.unitId));
    ref.invalidate(unitPaymentsProvider(widget.unitId));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.payTitle)),
      body: _started == null ? _form(t) : _waiting(t, _started!),
    );
  }

  Widget _form(AppLocalizations t) {
    final ready = ref.watch(_readyProvider(widget.societyId)).value;
    final fees = ref.watch(_feesProvider(widget.societyId)).value ?? const FeeSettings();
    if (ready == false) {
      return Padding(
        padding: const EdgeInsets.all(AanganSpace.xl),
        child: Text(t.onlineNotReady, key: const Key('online-not-ready'), style: const TextStyle(fontSize: 18)),
      );
    }
    final paise = rupeesToPaise(_amount.text) ?? 0;
    final fee = fees.feeFor(_method, paise);
    return ListView(
      padding: const EdgeInsets.all(AanganSpace.lg),
      children: [
        TextField(
          key: const Key('pay-amount'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          decoration: InputDecoration(labelText: t.payAmount, prefixText: '₹ ', helperText: t.payAmountHelp),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AanganSpace.lg),
        RadioGroup<PayMethod>(
          groupValue: _method,
          onChanged: (m) => setState(() => _method = m ?? PayMethod.upi),
          child: Column(children: [
            for (final m in const [PayMethod.upi, PayMethod.card, PayMethod.netbanking])
              RadioListTile<PayMethod>(
                key: Key('method-${m.name}'),
                value: m,
                title: Text(t.payMethodName(m)),
                subtitle: Text(fees.bpFor(m) == 0 ? t.noFee : t.feeLine(formatInr(fees.feeFor(m, paise), showPaise: true))),
              ),
          ]),
        ),
        if (_error != null) Text(_error!, style: const TextStyle(color: AanganColors.danger)),
        const SizedBox(height: AanganSpace.lg),
        FilledButton(
          key: const Key('pay-submit'),
          onPressed: _busy || ready != true ? null : _pay,
          child: Text(t.payTotal(formatInr(paise + fee, showPaise: (paise + fee) % 100 != 0)), style: const TextStyle(fontSize: 18)),
        ),
      ],
    );
  }

  Widget _waiting(AppLocalizations t, PaymentStart start) {
    final repo = ref.read(paymentRepositoryProvider);
    return StreamBuilder<Payment>(
      stream: repo.watchPayment(start.paymentId),
      builder: (context, snap) {
        final p = snap.data;
        if (p != null && p.captured) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AanganSpace.xl),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_circle, color: AanganColors.success, size: 72),
                Text(t.paymentDone, style: Theme.of(context).textTheme.headlineSmall),
                Text(formatInr(p.amountPaise), style: Theme.of(context).textTheme.headlineMedium),
                Text(t.receiptNumber(p.receiptNumber ?? ''), key: const Key('receipt-number')),
                const SizedBox(height: AanganSpace.xl),
                FilledButton(key: const Key('pay-done'), onPressed: _finish, child: Text(t.done)),
              ]),
            ),
          );
        }
        if (p != null && p.status == 'failed') {
          return Padding(
            padding: const EdgeInsets.all(AanganSpace.xl),
            child: Column(children: [
              Text(t.paymentFailed(p.failureReason ?? ''), style: const TextStyle(color: AanganColors.danger, fontSize: 18)),
              const SizedBox(height: AanganSpace.lg),
              FilledButton(onPressed: () => setState(() => _started = null), child: Text(t.retry)),
            ]),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AanganSpace.xl),
          child: Column(children: [
            const LinearProgressIndicator(),
            const SizedBox(height: AanganSpace.lg),
            Text(t.paymentWaiting, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            // Demo mode has no payment page: stand in for the confirmation.
            if (start.url == null && repo is DemoPaymentRepository) ...[
              const SizedBox(height: AanganSpace.xl),
              OutlinedButton(
                key: const Key('demo-confirm'),
                onPressed: () => repo.completeDemo(start.paymentId),
                child: Text(t.demoConfirmPayment),
              ),
            ],
          ]),
        );
      },
    );
  }
}

/// Receipts, newest first (Dues tab).
class PaymentHistory extends ConsumerWidget {
  const PaymentHistory({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final payments = ref.watch(unitPaymentsProvider(unitId)).value ?? const <Payment>[];
    if (payments.isEmpty) return const SizedBox.shrink();
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: AanganSpace.lg),
      Text(t.paymentsTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      for (final p in payments)
        ListTile(
          key: Key('payment-${p.receiptNumber}'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.receipt_outlined, color: AanganColors.success),
          title: Text(p.receiptNumber ?? ''),
          subtitle: Text('${t.payMethodName(p.method)} · ${date(p.receivedAt ?? p.createdAt)}'),
          trailing: Text(formatInr(p.amountPaise), style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
    ]);
  }
}
