import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gate/visit_widgets.dart';

/// One keypad for guest pre-approval codes and daily-help codes
/// (FR-GATE-01, FR-GATE-04). Codes are checked on the device, so this works
/// with no network (FR-GATE-06).
class CodeEntryScreen extends ConsumerStatefulWidget {
  const CodeEntryScreen({super.key});

  @override
  ConsumerState<CodeEntryScreen> createState() => _CodeEntryScreenState();
}

class _CodeEntryScreenState extends ConsumerState<CodeEntryScreen> {
  String _code = '';
  CodeMatch? _match;
  bool _busy = false;

  String get _society => ref.read(activeMembershipProvider)!.societyId;
  GateOffline get _gate => ref.read(gateOfflineProvider(_society).notifier);

  Future<void> _press(String key) async {
    setState(() {
      _match = null;
      if (key == 'clear') {
        _code = '';
      } else if (key == 'back') {
        if (_code.isNotEmpty) _code = _code.substring(0, _code.length - 1);
      } else if (_code.length < 6) {
        _code += key;
      }
    });
    if (_code.length == 6) {
      final match = await _gate.lookup(_code);
      if (mounted) setState(() => _match = match);
    }
  }

  Future<void> _act(Future<void> Function() action, String done) async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await action();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'clear', '0', 'back'];
    return Scaffold(
      appBar: AppBar(title: Text(t.enterCodeTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AanganSpace.lg),
              children: [
                Text(t.codeHint, textAlign: TextAlign.center, style: const TextStyle(color: AanganColors.ink2)),
                const SizedBox(height: AanganSpace.md),
                Text(
                  _code.padRight(6, '•').split('').join(' '),
                  key: const Key('code-display'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: 4),
                ),
                const SizedBox(height: AanganSpace.md),
                if (_match != null) _result(context, t, _match!),
                const SizedBox(height: AanganSpace.md),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  childAspectRatio: 1.8,
                  mainAxisSpacing: AanganSpace.sm,
                  crossAxisSpacing: AanganSpace.sm,
                  children: [
                    for (final k in keys)
                      OutlinedButton(
                        key: Key('key-$k'),
                        onPressed: _busy ? null : () => _press(k),
                        child: switch (k) {
                          'clear' => Text(t.clear),
                          'back' => const Icon(Icons.backspace_outlined),
                          _ => Text(k, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  GateRefusal? _refusal(VisitKind kind) => _gate.refusal(kind);

  /// This gate does not take this person: say where the problem is.
  Widget _refused(AppLocalizations t, VisitKind kind) {
    final gate = ref.read(gateOfflineProvider(_society)).gate!;
    return _Box(
      color: AanganColors.danger,
      background: const Color(0xFFFBEBEB),
      child: Text(t.gateRefusalText(gate, _refusal(kind)!, kind: kind),
          key: const Key('code-gate-refused'), style: const TextStyle(fontSize: 18)),
    );
  }

  Widget _result(BuildContext context, AppLocalizations t, CodeMatch match) {
    final title = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);
    return switch (match) {
      CodeInvalid() => _Box(
          color: AanganColors.danger,
          background: const Color(0xFFFBEBEB),
          child: Text(t.codeInvalid, key: const Key('code-invalid'), style: const TextStyle(fontSize: 18)),
        ),
      CodeUsedUp() => _Box(
          color: AanganColors.danger,
          background: const Color(0xFFFBEBEB),
          child: Text(t.codeUsedUp, key: const Key('code-used'), style: const TextStyle(fontSize: 18)),
        ),
      PassMatch(:final pass) when _refusal(pass.kind) != null => _refused(t, pass.kind),
      StaffMatch() when _refusal(VisitKind.dailyHelp) != null => _refused(t, VisitKind.dailyHelp),
      PassMatch(:final pass) => _Box(
          color: AanganColors.success,
          background: const Color(0xFFE5F4E4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(pass.guestName, style: title),
            Text('${t.passFor(pass.unitLabel ?? '')} · ${t.visitKindName(pass.kind)}'),
            Text(t.validUntil(visitTime(context, pass.validUntil)), style: const TextStyle(color: AanganColors.ink2)),
            const SizedBox(height: AanganSpace.md),
            FilledButton(
              key: const Key('admit-pass'),
              onPressed: _busy
                  ? null
                  : () => _act(() => _gate.admitPass(pass), t.guestLetIn(pass.guestName, pass.unitLabel ?? '')),
              child: Text(t.actionLetIn, style: const TextStyle(fontSize: 18)),
            ),
          ]),
        ),
      StaffMatch(:final staff) => _Box(
          color: AanganColors.brand,
          background: AanganColors.brandTint,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(staff.fullName, style: title),
            Text('${t.serviceName(staff.service)} · ${t.worksFor(staff.units.join(', '))}'),
            Text(
              t.policeVerification(t.verificationName(staff.verification)),
              key: const Key('staff-verification'),
              style: TextStyle(
                color: staff.verification == PoliceVerification.verified ? AanganColors.success : AanganColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AanganSpace.md),
            FilledButton(
              key: const Key('staff-check'),
              onPressed: _busy
                  ? null
                  : () => _act(
                        () => _gate.staffCheck(staff, checkIn: !staff.inside),
                        staff.inside ? t.staffCheckedOut(staff.fullName) : t.staffCheckedIn(staff.fullName),
                      ),
              child: Text(staff.inside ? t.checkOut : t.checkIn, style: const TextStyle(fontSize: 18)),
            ),
          ]),
        ),
    };
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.color, required this.background, required this.child});
  final Color color;
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AanganSpace.lg),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AanganRadius.md),
          border: Border.all(color: color),
        ),
        child: DefaultTextStyle.merge(style: const TextStyle(fontSize: 16), child: child),
      );
}
