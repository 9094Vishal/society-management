import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'members/members_page.dart';
import 'billing/billing_page.dart';
import 'members/gates_page.dart';
import 'members/staff_page.dart';

/// Console frame: a side rail on wide screens, a bottom bar below 800 px
/// (NFR-22: usable down to 360 px).
class ConsoleShell extends ConsumerStatefulWidget {
  const ConsoleShell({super.key, required this.membership});
  final Membership membership;

  @override
  ConsumerState<ConsoleShell> createState() => _ConsoleShellState();
}

class _ConsoleShellState extends ConsumerState<ConsoleShell> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final sections = [
      (Icons.dashboard_outlined, t.adminDashboard),
      (Icons.receipt_long_outlined, t.adminBilling),
      (Icons.people_outline, t.adminMembers),
      (Icons.badge_outlined, t.adminDailyHelp),
      (Icons.door_front_door_outlined, t.adminGates),
      (Icons.support_agent_outlined, t.adminHelpdesk),
      (Icons.campaign_outlined, t.adminNotices),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final body = switch (_section) {
      0 => const _Dashboard(),
      1 => BillingPage(societyId: widget.membership.societyId),
      2 => MembersPage(societyId: widget.membership.societyId),
      3 => StaffPage(societyId: widget.membership.societyId),
      4 => GatesPage(societyId: widget.membership.societyId),
      _ => Center(child: Text('${sections[_section].$2}: not built yet')),
    };
    final canSwitch = (ref.watch(membershipsProvider).value ?? const [])
            .where((m) => m.role.canManageSociety)
            .length >
        1;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.membership.societyName,
            style: const TextStyle(
                color: AanganColors.brand, fontWeight: FontWeight.w700)),
        actions: [
          if (canSwitch)
            IconButton(
              tooltip: t.switchSociety,
              icon: const Icon(Icons.swap_horiz),
              onPressed: () =>
                  ref.read(activeMembershipProvider.notifier).select(null),
            ),
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: wide
          ? Row(children: [
              NavigationRail(
                selectedIndex: _section,
                onDestinationSelected: (i) => setState(() => _section = i),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final (icon, label) in sections)
                    NavigationRailDestination(
                        icon: Icon(icon), label: Text(label)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _section,
              onDestinationSelected: (i) => setState(() => _section = i),
              destinations: [
                for (final (icon, label) in sections)
                  NavigationDestination(icon: Icon(icon), label: label),
              ],
            ),
    );
  }
}

/// Committee dashboard (FR-PORT-01). Sample figures until the data layer exists.
class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tiles = [
      (t.collectionRate, '82%'),
      (t.openTickets, '14'),
      (t.visitorsToday, '236'),
    ];
    return ListView(
      padding: const EdgeInsets.all(AanganSpace.xl),
      children: [
        Text(t.adminDashboard,
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AanganSpace.lg),
        Wrap(
          spacing: AanganSpace.lg,
          runSpacing: AanganSpace.lg,
          children: [
            for (final (label, value) in tiles)
              SizedBox(
                width: 260,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AanganSpace.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(color: AanganColors.ink2)),
                        const SizedBox(height: AanganSpace.sm),
                        Text(value,
                            style: Theme.of(context).textTheme.headlineMedium),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
