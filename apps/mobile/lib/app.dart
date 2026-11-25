import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      if (at != home) return home;
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/choose', builder: (_, _) => const MembershipPicker()),
      GoRoute(path: '/resident', builder: (_, _) => const ResidentShell()),
      GoRoute(path: '/guard', builder: (_, _) => const GuardHome()),
    ],
  );
});

class AanganMobileApp extends ConsumerWidget {
  const AanganMobileApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuard = ref.watch(activeMembershipProvider)?.role == MemberRole.guard;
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
