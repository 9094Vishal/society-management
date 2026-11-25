import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Whether the app was started with a Supabase backend. Overridden in main().
final backendEnabledProvider = Provider<bool>((_) => false);

sealed class AuthState {
  const AuthState();
}

class SignedOut extends AuthState {
  const SignedOut({this.error});
  final String? error;
}

class OtpSent extends AuthState {
  const OtpSent(this.phone, {this.error});
  final String phone;
  final String? error;
}

class SignedIn extends AuthState {
  const SignedIn(this.phone);
  final String phone;
}

/// Mobile-number + OTP login (FR-PLAT-01).
///
/// With a backend, Supabase Auth sends the SMS (configure an Indian SMS
/// provider such as MSG91 through Supabase's "Send SMS" hook, with a
/// DLT-registered template). Without one, demo mode accepts OTP 123456.
class AuthController extends Notifier<AuthState> {
  static const demoOtp = '123456';

  bool get _backend => ref.read(backendEnabledProvider);

  @override
  AuthState build() {
    if (_backend) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user?.phone != null) return SignedIn(user!.phone!);
    }
    return const SignedOut();
  }

  /// [localNumber] is the 10-digit Indian mobile number without +91.
  Future<void> sendOtp(String localNumber) async {
    final digits = localNumber.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      state = const SignedOut(error: 'Enter a valid 10-digit mobile number');
      return;
    }
    final phone = '+91$digits';
    try {
      if (_backend) {
        await Supabase.instance.client.auth.signInWithOtp(phone: phone);
      }
      state = OtpSent(phone);
    } on AuthException catch (e) {
      state = SignedOut(error: e.message);
    }
  }

  Future<void> verifyOtp(String otp) async {
    final current = state;
    if (current is! OtpSent) return;
    try {
      if (_backend) {
        await Supabase.instance.client.auth.verifyOTP(
          phone: current.phone,
          token: otp.trim(),
          type: OtpType.sms,
        );
      } else if (otp.trim() != demoOtp) {
        state = OtpSent(current.phone, error: 'Wrong OTP (demo OTP is $demoOtp)');
        return;
      }
      state = SignedIn(current.phone);
    } on AuthException catch (e) {
      state = OtpSent(current.phone, error: e.message);
    }
  }

  Future<void> signOut() async {
    if (_backend) await Supabase.instance.client.auth.signOut();
    state = const SignedOut();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
