import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/membership_picker.dart';

/// Guard tablet home, following the GuardHome board: large actions, each
/// task finished in 3 taps or fewer (NFR-18).
///
/// TODO(sprint 3): offline store (drift/SQLite) so pre-approval codes still
/// validate and entries queue without network (FR-GATE-06, NFR-05).
class GuardHome extends ConsumerWidget {
  const GuardHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final actions = [
      (Icons.person_add_alt_1, t.guardNewVisitor),
      (Icons.local_shipping_outlined, t.guardDelivery),
      (Icons.badge_outlined, t.guardDailyHelp),
      (Icons.pin_outlined, t.guardEnterCode),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('${ref.watch(activeMembershipProvider)?.societyName ?? t.appName} · ${t.roleGuard}'),
        actions: [
          const SwitchMembershipButton(),
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(AanganSpace.xl),
        crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
        mainAxisSpacing: AanganSpace.lg,
        crossAxisSpacing: AanganSpace.lg,
        children: [
          for (final (icon, label) in actions)
            FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AanganRadius.lg)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 48),
                const SizedBox(height: AanganSpace.md),
                Text(label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600)),
              ]),
            ),
        ],
      ),
    );
  }
}
