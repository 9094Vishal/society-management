import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/session/membership_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final backend = await initSupabase();
  runApp(ProviderScope(
    overrides: [
      backendEnabledProvider.overrideWithValue(backend),
      if (!backend) demoMembershipsProvider.overrideWithValue(demoMemberships),
      keyValueStoreProvider.overrideWithValue(PrefsStore(await SharedPreferences.getInstance())),
    ],
    child: const AanganMobileApp(),
  ));
}

/// Keeps the guard's offline queue and gate data across app restarts.
class PrefsStore implements KeyValueStore {
  PrefsStore(this._prefs);
  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? await _prefs.remove(key) : await _prefs.setString(key, value);
}
