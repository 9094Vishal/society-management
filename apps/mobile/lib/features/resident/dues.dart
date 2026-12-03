import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pay_screen.dart';

final unitBalanceProvider =
    FutureProvider.autoDispose.family<int, String>((ref, unitId) => ref.watch(billingRepositoryProvider).unitBalance(unitId));

final unitInvoicesProvider = FutureProvider.autoDispose.family<List<Invoice>, String>(
    (ref, unitId) => ref.watch(billingRepositoryProvider).invoices(unitId));

/// What the flat owes, from the society's ledger (ResidentDues board).
class BalanceCard extends ConsumerWidget {
  const BalanceCard({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final balance = ref.watch(unitBalanceProvider(unitId)).value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.duesTitle, style: text.titleMedium),
          const SizedBox(height: AanganSpace.sm),
          if (balance == null)
            const LinearProgressIndicator()
          else if (balance > 0) ...[
            Text(t.youOwe, style: const TextStyle(color: AanganColors.ink2)),
            Text(formatInr(balance), key: const Key('balance'), style: text.headlineMedium),
          ] else if (balance < 0)
            Text(t.paidAhead(formatInr(-balance)), key: const Key('balance'), style: text.titleLarge?.copyWith(color: AanganColors.success))
          else
            Text(t.nothingDue, key: const Key('balance'), style: text.titleLarge?.copyWith(color: AanganColors.success)),
          if ((balance ?? 0) > 0) ...[
            const SizedBox(height: AanganSpace.md),
            FilledButton(
              key: const Key('pay-now'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PayScreen(
                  unitId: unitId,
                  societyId: ref.read(activeMembershipProvider)!.societyId,
                  duePaise: balance!,
                ),
              )),
              child: Text(t.payNow),
            ),
          ],
        ]),
      ),
    );
  }
}

class DuesTab extends ConsumerWidget {
  const DuesTab({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final invoices = ref.watch(unitInvoicesProvider(unitId));
    final date = MaterialLocalizations.of(context).formatMediumDate;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(unitBalanceProvider(unitId));
        ref.invalidate(unitInvoicesProvider(unitId));
        ref.invalidate(unitPaymentsProvider(unitId));
      },
      child: ListView(
        padding: const EdgeInsets.all(AanganSpace.lg),
        children: [
          BalanceCard(unitId: unitId),
          const SizedBox(height: AanganSpace.lg),
          Text(t.billsTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          switch (invoices) {
            AsyncData(:final value) when value.isEmpty => Padding(
                padding: const EdgeInsets.all(AanganSpace.lg),
                child: Text(t.noBills, style: const TextStyle(color: AanganColors.ink3)),
              ),
            AsyncData(:final value) => Column(children: [
                for (final inv in value)
                  Card(
                    key: Key('invoice-${inv.number}'),
                    child: ExpansionTile(
                      title: Text(inv.number, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${date(inv.periodStart)} – ${date(inv.periodEnd)} · ${t.invoiceDue(date(inv.dueDate))}'),
                      trailing: Text(formatInr(inv.totalPaise), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      children: [
                        for (final l in inv.lines)
                          ListTile(dense: true, title: Text(l.description), trailing: Text(formatInr(l.amountPaise))),
                      ],
                    ),
                  ),
              ]),
            AsyncError() => Text(t.loadFailed),
            _ => const LinearProgressIndicator(),
          },
          PaymentHistory(unitId: unitId),
        ],
      ),
    );
  }
}
