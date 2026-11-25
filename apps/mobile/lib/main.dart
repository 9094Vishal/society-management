import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/session/membership_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await initSupabase();
  runApp(ProviderScope(
    overrides: [
      backendEnabledProvider.overrideWithValue(backend),
      if (!backend) demoMembershipsProvider.overrideWithValue(demoMemberships),
    ],
    child: const AanganMobileApp(),
  ));
}
