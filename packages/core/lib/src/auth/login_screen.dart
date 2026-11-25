import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../design/tokens.dart';
import 'auth_controller.dart';

/// Shared login screen for the phone app and the admin console.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final backend = ref.watch(backendEnabledProvider);
    final otpStep = auth is OtpSent;
    final error = switch (auth) {
      SignedOut(:final error) => error,
      OtpSent(:final error) => error,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(AanganSpace.xl),
              children: [
                Text(t.appName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AanganColors.brand, fontWeight: FontWeight.w700)),
                const SizedBox(height: AanganSpace.sm),
                Text(t.loginTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AanganSpace.xl),
                if (!backend) ...[
                  Container(
                    padding: const EdgeInsets.all(AanganSpace.md),
                    decoration: BoxDecoration(
                      color: AanganColors.warningSurface,
                      borderRadius: BorderRadius.circular(AanganRadius.md),
                    ),
                    child: Text(t.demoModeNotice,
                        style: const TextStyle(color: AanganColors.warning)),
                  ),
                  const SizedBox(height: AanganSpace.lg),
                ],
                TextField(
                  key: const Key('phone'),
                  controller: _phone,
                  enabled: !otpStep,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                      labelText: t.phoneLabel, prefixText: '+91 '),
                ),
                if (otpStep) ...[
                  const SizedBox(height: AanganSpace.lg),
                  TextField(
                    key: const Key('otp'),
                    controller: _otp,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(labelText: t.otpLabel),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: AanganSpace.sm),
                  Text(error, style: const TextStyle(color: AanganColors.danger)),
                ],
                const SizedBox(height: AanganSpace.xl),
                FilledButton(
                  key: const Key('submit'),
                  onPressed: _busy
                      ? null
                      : () => _run(otpStep
                          ? () => controller.verifyOtp(_otp.text)
                          : () => controller.sendOtp(_phone.text)),
                  child: Text(otpStep ? t.verify : t.sendOtp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
