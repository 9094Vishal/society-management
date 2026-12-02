import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/flat/my_flat_screen.dart';
import 'features/guard/guard_home.dart';
import 'features/resident/resident_shell.dart';
import 'features/session/membership_picker.dart';

final _routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(activeMembershipProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(authControllerProvider) is SignedIn;
      final role = ref.read(activeMembershipProvider)?.role;
      final at = state.matchedLocation;
      if (!signedIn) return at == '/login' ? null : '/login';
      if (role == null) return at == '/choose' ? null : '/choose';
      final home = role == MemberRole.guard ? '/guard' : '/resident';
      if (at != home && !at.startsWith('$home/')) return home;
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/choose', builder: (_, _) => const MembershipPicker()),
      GoRoute(
        path: '/resident',
        builder: (_, _) => const ResidentShell(),
        routes: [
          GoRoute(path: 'flat', builder: (_, _) => const MyFlatScreen()),
          GoRoute(path: 'directory', builder: (_, _) => const DirectoryScreen()),
        ],
      ),
      GoRoute(path: '/guard', builder: (_, _) => const GuardHome()),
    ],
  );
});

class AanganMobileApp extends ConsumerWidget {
  const AanganMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuard = ref.watch(activeMembershipProvider)?.role == MemberRole.guard;
    // Register for push once a society is chosen; forget the device on logout.
    ref.listen(activeMembershipProvider, (previous, next) {
      if (previous == null && next != null) ref.read(pushServiceProvider).register();
    });
    ref.listen(authControllerProvider, (_, next) {
      if (next is SignedOut) ref.read(pushServiceProvider).unregister();
    });
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: buildAanganTheme(guard: isGuard),
      routerConfig: ref.watch(_routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
