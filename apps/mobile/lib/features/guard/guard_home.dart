import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../community/notices.dart';
import '../gate/alerts.dart';
import '../gate/visit_widgets.dart';
import '../session/membership_picker.dart';
import 'code_entry_screen.dart';
import 'new_visitor_screen.dart';
import 'vehicle_screen.dart';

/// Guard tablet home, following the GuardHome board: large actions on top,
/// and every visitor at the gate below, updating live (FR-GATE-02, NFR-18).
///
/// Every action goes through the device's offline queue (GateOffline), so
/// the gate keeps working without network (FR-GATE-06, NFR-05).
class GuardHome extends ConsumerWidget {
  const GuardHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final membership = ref.watch(activeMembershipProvider);
    void open(VisitKind kind) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NewVisitorScreen(kind: kind)));
    void codes() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CodeEntryScreen()));
    // Start the offline layer (downloads passes and staff, sends the queue).
    if (membership != null) ref.watch(gateOfflineProvider(membership.societyId));

    final actions = [
      (const Key('guard-new-visitor'), Icons.person_add_alt_1, t.guardNewVisitor, () => open(VisitKind.guest)),
      (const Key('guard-delivery'), Icons.local_shipping_outlined, t.guardDelivery, () => open(VisitKind.delivery)),
      (const Key('guard-daily-help'), Icons.badge_outlined, t.guardDailyHelp, codes),
      (const Key('guard-code'), Icons.pin_outlined, t.guardEnterCode, codes),
      (
        const Key('guard-vehicle'),
        Icons.directions_car_outlined,
        t.guardVehicle,
        () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const VehicleScreen())),
      ),
    ];
    final wide = MediaQuery.sizeOf(context).width > 700;

    return Scaffold(
      appBar: AppBar(
        title: Text('${membership?.societyName ?? t.appName} · ${t.roleGuard}'),
        actions: [
          if (membership != null) _GatePicker(societyId: membership.societyId),
          if (membership != null)
            IconButton(
              key: const Key('raise-alarm'),
              tooltip: t.raiseAlarm,
              icon: const Icon(Icons.campaign, color: AanganColors.danger),
              onPressed: () => showAlertSheet(
                context,
                title: t.raiseAlarm,
                kinds: const [AlertKind.fire, AlertKind.medical, AlertKind.security],
                send: (kind, note) => ref.read(gateRepositoryProvider).raiseAlarm(membership.societyId, kind,
                    note: note, gateId: ref.read(gateOfflineProvider(membership.societyId)).gateId),
              ),
            ),
          const SwitchMembershipButton(),
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Column(children: [
        if (membership != null) EmergencyBanner(societyId: membership.societyId),
        if (membership != null) AlertsPanel(societyId: membership.societyId, responder: true),
        if (membership != null) _SyncBanner(societyId: membership.societyId),
        Padding(
          padding: const EdgeInsets.all(AanganSpace.lg),
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: wide ? 5 : 3,
            childAspectRatio: wide ? 1.5 : 1.1,
            mainAxisSpacing: AanganSpace.md,
            crossAxisSpacing: AanganSpace.md,
            children: [
              for (final (key, icon, label, onTap) in actions)
                FilledButton(
                  key: key,
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AanganRadius.lg))),
                  // Scales down rather than overflowing on small phones and long labels.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(icon, size: 40),
                      const SizedBox(height: AanganSpace.sm),
                      Text(label,
                          textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(t.atTheGate, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ),
        Expanded(
          child: membership == null
              ? const SizedBox.shrink()
              : switch (ref.watch(societyVisitsProvider(membership.societyId))) {
                  AsyncData(:final value) => _GateList(visits: _today(value)),
                  AsyncError() => Center(child: Text(t.loadFailed)),
                  _ => const Center(child: CircularProgressIndicator()),
                },
        ),
      ]),
    );
  }

  /// Open visits first (they need the guard), then today's finished ones.
  static List<Visit> _today(List<Visit> all) {
    final now = DateTime.now();
    final today = all.where((v) =>
        v.status.isOpen || (v.createdAt.year == now.year && v.createdAt.month == now.month && v.createdAt.day == now.day));
    return [...today.where((v) => v.status.isOpen), ...today.where((v) => !v.status.isOpen)];
  }
}

class _GateList extends ConsumerWidget {
  const _GateList({required this.visits});
  final List<Visit> visits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    if (visits.isEmpty) return Center(child: Text(t.noVisitorsToday, style: const TextStyle(fontSize: 18)));

    // Queued: works offline; refusals show in the sync banner.
    Future<void> act(Visit v, GuardAction a) => ref.read(gateOfflineProvider(v.societyId).notifier).guardAction(v.id, a);

    return ListView.separated(
      padding: const EdgeInsets.all(AanganSpace.lg),
      itemCount: visits.length,
      separatorBuilder: (_, _) => const SizedBox(height: AanganSpace.sm),
      itemBuilder: (context, i) {
        final v = visits[i];
        final actions = GuardAction.availableFor(v);
        // The one thing the guard most likely needs to do next gets a big button.
        final main = actions
            .where((a) => a == GuardAction.letIn || a == GuardAction.exit || a == GuardAction.parcelCollected)
            .firstOrNull;
        final others = actions.where((a) => a != main).toList();
        return Card(
          key: Key('gate-visit-${v.visitorName}'),
          child: Padding(
            padding: const EdgeInsets.all(AanganSpace.md),
            child: Row(children: [
              VisitAvatar(visit: v, size: 56),
              const SizedBox(width: AanganSpace.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.unitLabel == null ? v.visitorName : '${v.visitorName} → ${v.unitLabel}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Wrap(spacing: AanganSpace.sm, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    VisitStatusBadge(status: v.status),
                    Text(
                        [
                          t.visitKindName(v.kind),
                          visitTime(context, v.createdAt),
                          if (v.collectedAt != null) t.parcelCollectedAt(visitTime(context, v.collectedAt!)),
                        ].join(' · '),
                        style: const TextStyle(color: AanganColors.ink2)),
                  ]),
                ]),
              ),
              if (main != null)
                FilledButton(
                  key: Key('${main.dbName}-${v.visitorName}'),
                  onPressed: () => act(v, main),
                  child: Text(t.guardActionName(main), style: const TextStyle(fontSize: 18)),
                ),
              if (others.isNotEmpty)
                PopupMenuButton<GuardAction>(
                  key: Key('more-${v.visitorName}'),
                  tooltip: t.moreActions,
                  onSelected: (a) => act(v, a),
                  itemBuilder: (_) => [
                    for (final a in others) PopupMenuItem(value: a, child: Text(t.guardActionName(a))),
                  ],
                ),
            ]),
          ),
        );
      },
    );
  }
}

/// Tells the guard when they are offline, what is waiting to sync, and what
/// the server refused.
class _SyncBanner extends ConsumerWidget {
  const _SyncBanner({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(gateOfflineProvider(societyId));
    final lines = <Widget>[
      if (!s.online)
        Text(t.offlineBanner(s.pending.length), key: const Key('offline-banner'))
      else if (s.pending.isNotEmpty)
        Text(t.syncingBanner(s.pending.length), key: const Key('syncing-banner')),
      if (s.refused.isNotEmpty) ...[
        Text(t.refusedBanner(s.refused.length), style: const TextStyle(fontWeight: FontWeight.w700)),
        for (final r in s.refused) Text('• $r'),
      ],
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Material(
      color: s.refused.isNotEmpty ? const Color(0xFFFBEBEB) : AanganColors.warningSurface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg, vertical: AanganSpace.sm),
        child: Row(children: [
          Icon(s.online ? Icons.sync : Icons.cloud_off, color: AanganColors.warning),
          const SizedBox(width: AanganSpace.md),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines)),
          if (s.refused.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(gateOfflineProvider(societyId).notifier).dismissRefused(),
              child: Text(t.dismiss),
            ),
        ]),
      ),
    );
  }
}

/// Which gate this device is at (FR-GATE-05). Shown only with several gates.
class _GatePicker extends ConsumerWidget {
  const _GatePicker({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final s = ref.watch(gateOfflineProvider(societyId));
    final gates = s.snapshot.gates.where((g) => g.active).toList();
    if (gates.length < 2) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      key: const Key('gate-picker'),
      tooltip: t.chooseGate,
      onSelected: (id) => ref.read(gateOfflineProvider(societyId).notifier).selectGate(id),
      itemBuilder: (_) => [
        for (final g in gates) CheckedPopupMenuItem(value: g.id, checked: g.id == s.gateId, child: Text(g.name)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AanganSpace.sm),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.door_front_door_outlined),
          const SizedBox(width: AanganSpace.xs),
          Text(s.gate?.name ?? t.chooseGate, key: const Key('current-gate')),
          const Icon(Icons.arrow_drop_down),
        ]),
      ),
    );
  }
}
