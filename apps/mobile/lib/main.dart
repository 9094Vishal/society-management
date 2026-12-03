import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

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
      paymentLauncherProvider.overrideWithValue(BrowserPaymentLauncher()),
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

/// Opens the payment page in the browser (or a UPI app, if the page hands off to one).
class BrowserPaymentLauncher implements PaymentLauncher {
  @override
  Future<void> open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }
}
