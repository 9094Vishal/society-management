import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sample memberships for demo mode (no backend): a flat and a guard post in
/// the same society, so a visitor logged as the guard can be approved as
/// the resident.
const demoMemberships = [
  Membership(
    id: 'demo-resident',
    societyId: 'demo-society',
    societyName: 'Green Meadows',
    city: 'Pune',
    unitId: 'demo-unit',
    unitLabel: 'A-101',
    role: MemberRole.owner,
  ),
  Membership(
    id: 'demo-guard',
    societyId: 'demo-society',
    societyName: 'Green Meadows',
    city: 'Pune',
    role: MemberRole.guard,
  ),
];

/// After login: picks the society and flat (or guard post) to use.
/// One membership is selected automatically (FR-PLAT-04).
class MembershipPicker extends ConsumerWidget {
  const MembershipPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final memberships = ref.watch(membershipsProvider);
    final select = ref.read(activeMembershipProvider.notifier).select;

    Widget body = switch (memberships) {
      AsyncData(:final value) when value.isEmpty => _Message(text: t.noMemberships),
      AsyncData(:final value) when value.length == 1 => Builder(builder: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) => select(value.single));
          return const Center(child: CircularProgressIndicator());
        }),
      AsyncData(:final value) => ListView(
          padding: const EdgeInsets.all(AanganSpace.lg),
          children: [
            for (final (i, m) in value.indexed)
              Card(
                child: ListTile(
                  key: Key('membership-$i'),
                  minTileHeight: AanganTouch.guard,
                  leading: Icon(m.role == MemberRole.guard ? Icons.shield_outlined : Icons.home_outlined,
                      color: AanganColors.brand),
                  title: Text(m.societyName),
                  subtitle: Text(m.role == MemberRole.guard ? t.roleGuard : (m.unitLabel ?? t.roleResident)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => select(m),
                ),
              ),
          ],
        ),
      AsyncError() => _Message(
          text: t.loadFailed,
          action: TextButton(onPressed: () => ref.invalidate(membershipsProvider), child: Text(t.retry)),
        ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(t.chooseSociety),
        actions: [
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AanganSpace.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            ?action,
          ]),
        ),
      );
}

/// App-bar button to go back to the picker; shown only with several memberships.
class SwitchMembershipButton extends ConsumerWidget {
  const SwitchMembershipButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(membershipsProvider).value?.length ?? 0;
    if (count < 2) return const SizedBox.shrink();
    return IconButton(
      tooltip: AppLocalizations.of(context).switchSociety,
      icon: const Icon(Icons.swap_horiz),
      onPressed: () => ref.read(activeMembershipProvider.notifier).select(null),
    );
  }
}
