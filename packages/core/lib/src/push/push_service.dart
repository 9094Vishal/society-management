import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Registers this device for push notifications (FR-PLAT-05) and reports
/// taps on them.
///
/// The Firebase Cloud Messaging version needs a Firebase project
/// (google-services.json / GoogleService-Info.plist), which does not exist
/// yet. Until then the app uses [NoopPushService]: visitor requests still
/// arrive in real time while the app is open, and by SMS otherwise once
/// the notify-visit function is deployed.
abstract interface class PushService {
  /// Asks permission if needed, then saves this device's token with
  /// `register_push_token`.
  Future<void> register();

  /// Removes this device's token on logout.
  Future<void> unregister();
}

class NoopPushService implements PushService {
  @override
  Future<void> register() async {}

  @override
  Future<void> unregister() async {}
}

final pushServiceProvider = Provider<PushService>((_) => NoopPushService());
