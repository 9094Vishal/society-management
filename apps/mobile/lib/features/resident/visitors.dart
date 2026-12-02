import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gate/visit_widgets.dart';
import 'preapprove_screen.dart';

Future<void> _decide(BuildContext context, WidgetRef ref, Visit v, VisitStatus decision) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(gateRepositoryProvider).decide(v.id, decision);
  } on SocietyRepositoryException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
  }
}

/// A visitor waiting at the gate, with the resident's answers
/// (ResidentApproval board; FR-GATE-02).
class ApprovalCard extends ConsumerWidget {
  const ApprovalCard({super.key, required this.visit, this.onDecided});
  final Visit visit;
  final VoidCallback? onDecided;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final v = visit;
    Future<void> answer(VisitStatus s) async {
      await _decide(context, ref, v, s);
      onDecided?.call();
    }

    return Card(
      key: Key('approval-${v.visitorName}'),
      color: AanganColors.warningSurface,
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            VisitAvatar(visit: v, size: 72),
            const SizedBox(width: AanganSpace.lg),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.visitorAtGate(v.visitorName),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text([v.purpose ?? t.visitKindName(v.kind), visitTime(context, v.createdAt)].join(' · '),
                    style: const TextStyle(color: AanganColors.ink2)),
                if (v.vehicleNumber != null) Text(formatVehicleNumber(v.vehicleNumber!)),
              ]),
            ),
          ]),
          const SizedBox(height: AanganSpace.lg),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: Key('deny-${v.visitorName}'),
                style: OutlinedButton.styleFrom(foregroundColor: AanganColors.danger),
                onPressed: () => answer(VisitStatus.denied),
                child: Text(t.deny),
              ),
            ),
            if (v.kind == VisitKind.delivery) ...[
              const SizedBox(width: AanganSpace.sm),
              Expanded(
                child: OutlinedButton(
                  key: Key('leave-${v.visitorName}'),
                  onPressed: () => answer(VisitStatus.leftAtGate),
                  child: Text(t.leaveAtGate, textAlign: TextAlign.center),
                ),
              ),
            ],
            const SizedBox(width: AanganSpace.sm),
            Expanded(
              child: FilledButton(
                key: Key('approve-${v.visitorName}'),
                style: FilledButton.styleFrom(backgroundColor: AanganColors.success),
                onPressed: () => answer(VisitStatus.approved),
                child: Text(t.approve),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Opens a full-screen request the moment a new visitor is logged for the
/// flat while the app is open. (When it is closed, push or SMS does this.)
class VisitRequestListener extends ConsumerStatefulWidget {
  const VisitRequestListener({super.key, required this.unitId, required this.child});
  final String unitId;
  final Widget child;

  @override
  ConsumerState<VisitRequestListener> createState() => _VisitRequestListenerState();
}

class _VisitRequestListenerState extends ConsumerState<VisitRequestListener> {
  /// Requests already present when the screen opened, or already shown.
  final _seen = <String>{};
  bool _primed = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(unitVisitsProvider(widget.unitId), (_, next) {
      final visits = next.value;
      if (visits == null) return;
      final pending = visits.where((v) => v.status == VisitStatus.pending).toList();
      if (!_primed) {
        // Requests that were already waiting show on the Home tab; only new ones pop up.
        _primed = true;
        _seen.addAll(pending.map((v) => v.id));
        return;
      }
      for (final v in pending.where((v) => !_seen.contains(v.id))) {
        _seen.add(v.id);
        showDialog<void>(
          context: context,
          builder: (dialogContext) => Dialog(
            insetPadding: const EdgeInsets.all(AanganSpace.lg),
            backgroundColor: Colors.transparent,
            child: ApprovalCard(visit: v, onDecided: () => Navigator.of(dialogContext).pop()),
          ),
        );
      }
    });
    return widget.child;
  }
}

/// Requests waiting for this flat, shown at the top of Home.
class PendingVisits extends ConsumerWidget {
  const PendingVisits({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = (ref.watch(unitVisitsProvider(unitId)).value ?? const <Visit>[])
        .where((v) => v.status == VisitStatus.pending)
        .toList();
    return Column(children: [
      for (final v in pending) Padding(padding: const EdgeInsets.only(bottom: AanganSpace.md), child: ApprovalCard(visit: v)),
    ]);
  }
}

/// The flat's visitor history.
class VisitorsTab extends ConsumerWidget {
  const VisitorsTab({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return switch (ref.watch(unitVisitsProvider(unitId))) {
      AsyncData(:final value) => ListView(
          padding: const EdgeInsets.all(AanganSpace.lg),
          children: [
            ActivePasses(unitId: unitId),
            if (value.isEmpty) Padding(padding: const EdgeInsets.all(AanganSpace.xl), child: Center(child: Text(t.noVisits))),
            for (final v in value)
              v.status == VisitStatus.pending
                  ? Padding(padding: const EdgeInsets.only(bottom: AanganSpace.md), child: ApprovalCard(visit: v))
                  : ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: VisitAvatar(visit: v),
                      title: Text(v.visitorName),
                      subtitle: Text([
                        v.purpose ?? t.visitKindName(v.kind),
                        visitTime(context, v.createdAt),
                        if (v.decisionChannel == 'guard_call') t.decidedOnCall,
                        if (v.collectedAt != null) t.parcelCollectedAt(visitTime(context, v.collectedAt!)),
                      ].join(' · ')),
                      trailing: VisitStatusBadge(status: v.status),
                    ),
          ],
        ),
      AsyncError() => Center(child: Text(t.loadFailed)),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
