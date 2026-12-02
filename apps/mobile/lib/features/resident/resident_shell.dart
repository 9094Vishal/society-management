import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../session/membership_picker.dart';
import '../gate/alerts.dart';
import 'preapprove_screen.dart';
import 'visitors.dart';

/// Resident app frame. Screens follow the ResidentApproval, ResidentPreapprove,
/// ResidentDues and ResidentHelpdesk boards on the design canvas.
class ResidentShell extends ConsumerStatefulWidget {
  const ResidentShell({super.key});

  @override
  ConsumerState<ResidentShell> createState() => _ResidentShellState();
}

class _ResidentShellState extends ConsumerState<ResidentShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final unitId = ref.watch(activeMembershipProvider)?.unitId;
    final pages = [
      _HomeTab(t: t, unitId: unitId, societyId: ref.watch(activeMembershipProvider)?.societyId),
      unitId == null ? _Placeholder(title: t.navVisitors, note: 'FR-GATE-01') : VisitorsTab(unitId: unitId),
      _Placeholder(title: t.duesTitle, note: 'FR-BILL-04, FR-BILL-06'),
      _Placeholder(title: t.navHelpdesk, note: 'FR-HELP-01 to 03'),
    ];
    final scaffold = Scaffold(
      appBar: AppBar(
        title: _MembershipTitle(membership: ref.watch(activeMembershipProvider)),
        actions: [
          if (ref.watch(activeMembershipProvider)?.unitId != null)
            IconButton(
              key: const Key('my-flat'),
              tooltip: t.myFlat,
              icon: const Icon(Icons.apartment_outlined),
              onPressed: () => context.push('/resident/flat'),
            ),
          const SwitchMembershipButton(),
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined), label: t.navHome),
          NavigationDestination(
              icon: const Icon(Icons.people_outline), label: t.navVisitors),
          NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined), label: t.navDues),
          NavigationDestination(
              icon: const Icon(Icons.support_agent_outlined),
              label: t.navHelpdesk),
        ],
      ),
    );
    return unitId == null ? scaffold : VisitRequestListener(unitId: unitId, child: scaffold);
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.t, required this.unitId, required this.societyId});
  final AppLocalizations t;
  final String? unitId;
  final String? societyId;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AanganSpace.lg),
      children: [
        if (societyId != null) AlertsPanel(societyId: societyId!, responder: false),
        const SizedBox(height: AanganSpace.sm),
        if (unitId != null) PendingVisits(unitId: unitId!),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AanganSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.duesTitle, style: text.titleMedium),
                const SizedBox(height: AanganSpace.sm),
                // Sample amount until billing is connected.
                Text(formatInr(345000), style: text.headlineMedium),
                const SizedBox(height: AanganSpace.md),
                FilledButton(onPressed: () {}, child: Text(t.payNow)),
              ],
            ),
          ),
        ),
        const SizedBox(height: AanganSpace.md),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('open-preapprove'),
              onPressed: unitId == null
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PreapproveScreen())),
              icon: const Icon(Icons.qr_code_2),
              label: Text(t.preapproveGuest, textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: AanganSpace.md),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.build_outlined),
              label: Text(t.raiseComplaint, textAlign: TextAlign.center),
            ),
          ),
        ]),
        const SizedBox(height: AanganSpace.md),
        FilledButton.icon(
          key: const Key('sos'),
          style: FilledButton.styleFrom(backgroundColor: AanganColors.danger),
          onPressed: unitId == null
              ? null
              : () => showAlertSheet(
                    context,
                    title: t.sosTitle,
                    help: t.sosHelp,
                    kinds: AlertKind.values,
                    send: (kind, note) async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await ProviderScope.containerOf(context).read(gateRepositoryProvider).raiseSos(unitId!, kind, note: note);
                        messenger
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text(t.alertSent)));
                      } on SocietyRepositoryException catch (e) {
                        messenger.showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
                      }
                    },
                  ),
          icon: const Icon(Icons.sos),
          label: Text(t.sos),
        ),
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.note});
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AanganSpace.sm),
          Text('Not built yet: $note',
              style: const TextStyle(color: AanganColors.ink3)),
        ]),
      );
}

class _MembershipTitle extends StatelessWidget {
  const _MembershipTitle({required this.membership});
  final Membership? membership;

  @override
  Widget build(BuildContext context) {
    final m = membership;
    if (m == null) return Text(AppLocalizations.of(context).appName);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(m.societyName, style: const TextStyle(fontWeight: FontWeight.w700)),
      if (m.unitLabel != null)
        Text(m.unitLabel!, style: const TextStyle(fontSize: 13, color: AanganColors.ink2)),
    ]);
  }
}
