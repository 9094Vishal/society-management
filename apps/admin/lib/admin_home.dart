import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'console_shell.dart';
import 'setup/create_society_screen.dart';

/// Decides what a console visitor sees: login, society setup, a society
/// picker, or the console for the chosen society.
class AdminHome extends ConsumerWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authControllerProvider) is! SignedIn) return const LoginScreen();

    final active = ref.watch(activeMembershipProvider);
    if (active != null) return ConsoleShell(membership: active);

    final t = AppLocalizations.of(context);
    return switch (ref.watch(membershipsProvider)) {
      AsyncData(:final value) => _choose(context, ref, value.where((m) => m.role.canManageSociety).toList()),
      AsyncError() => Scaffold(
          body: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(t.loadFailed),
              TextButton(onPressed: () => ref.invalidate(membershipsProvider), child: Text(t.retry)),
            ]),
          ),
        ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

  Widget _choose(BuildContext context, WidgetRef ref, List<Membership> manageable) {
    if (manageable.isEmpty) return const CreateSocietyScreen();
    if (manageable.length == 1) {
      // Select after this frame; selecting during build is not allowed.
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => ref.read(activeMembershipProvider.notifier).select(manageable.single));
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return SocietyPicker(memberships: manageable);
  }
}

class SocietyPicker extends ConsumerWidget {
  const SocietyPicker({super.key, required this.memberships});
  final List<Membership> memberships;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.chooseSociety)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(AanganSpace.xl),
            children: [
              for (final m in memberships)
                Card(
                  child: ListTile(
                    title: Text(m.societyName),
                    subtitle: m.city == null ? null : Text(m.city!),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => ref.read(activeMembershipProvider.notifier).select(m),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
