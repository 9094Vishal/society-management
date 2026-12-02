import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../flat/flat_providers.dart';
import '../gate/visit_widgets.dart';

/// Resident pre-approves a guest and gets a code to share (FR-GATE-01,
/// ResidentPreapprove board). "One visit today" is a one-time code until
/// midnight; "Several days" lets a frequent guest in any number of times.
class PreapproveScreen extends ConsumerStatefulWidget {
  const PreapproveScreen({super.key});

  @override
  ConsumerState<PreapproveScreen> createState() => _PreapproveScreenState();
}

class _PreapproveScreenState extends ConsumerState<PreapproveScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  VisitKind _kind = VisitKind.guest;
  bool _recurring = false;
  int _days = 7;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    final m = ref.read(activeMembershipProvider)!;
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59);
    setState(() => _busy = true);
    VisitorPass? pass;
    final ok = await runAction(context, () async {
      pass = await ref.read(residentRepositoryProvider).createPass(
            m.unitId!,
            guestName: _name.text.trim(),
            guestPhone: _phone.text.trim().isEmpty ? null : normalizeIndianMobile(_phone.text),
            kind: _kind,
            validFrom: now.subtract(const Duration(minutes: 1)),
            validUntil: _recurring ? endOfToday.add(Duration(days: _days - 1)) : endOfToday,
            maxUses: _recurring ? null : 1,
          );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok || pass == null) return;
    ref.invalidate(passesProvider(m.unitId!));
    await showDialog<void>(context: context, builder: (_) => PassCreatedDialog(pass: pass!, societyName: m.societyName));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return Scaffold(
      appBar: AppBar(title: Text(t.preapproveGuest)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AanganSpace.lg),
          children: [
            TextFormField(
              key: const Key('guest-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: t.guestName),
              validator: (v) => (v ?? '').trim().isEmpty ? t.requiredField : null,
            ),
            gap,
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: t.guestPhoneOptional, prefixText: '+91 '),
              validator: (v) =>
                  (v ?? '').trim().isNotEmpty && normalizeIndianMobile(v!) == null ? t.invalidPhone : null,
            ),
            gap,
            Wrap(spacing: AanganSpace.sm, children: [
              for (final k in const [VisitKind.guest, VisitKind.cab, VisitKind.delivery, VisitKind.service])
                ChoiceChip(label: Text(t.visitKindName(k)), selected: _kind == k, onSelected: (_) => setState(() => _kind = k)),
            ]),
            gap,
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(t.passOnce)),
                ButtonSegment(value: true, label: Text(t.passDays)),
              ],
              selected: {_recurring},
              onSelectionChanged: (s) => setState(() => _recurring = s.single),
            ),
            if (_recurring)
              Row(children: [
                IconButton(
                    onPressed: _days > 2 ? () => setState(() => _days--) : null, icon: const Icon(Icons.remove_circle_outline)),
                Text(t.passDaysCount(_days), style: const TextStyle(fontSize: 18)),
                IconButton(
                    onPressed: _days < 90 ? () => setState(() => _days++) : null, icon: const Icon(Icons.add_circle_outline)),
              ]),
            const SizedBox(height: AanganSpace.xl),
            FilledButton(key: const Key('create-pass'), onPressed: _busy ? null : _create, child: Text(t.createPass)),
          ],
        ),
      ),
    );
  }
}

/// Shows the new code big, with a ready-to-send message.
class PassCreatedDialog extends StatelessWidget {
  const PassCreatedDialog({super.key, required this.pass, required this.societyName});
  final VisitorPass pass;
  final String societyName;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final until = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).add_jm().format(pass.validUntil);
    final message = t.passShareMessage(societyName, pass.code, until);
    return AlertDialog(
      title: Text(t.passCreatedTitle(pass.guestName)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(pass.code,
            key: const Key('new-pass-code'),
            style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: 6, color: AanganColors.brand)),
        Text(t.validUntil(until)),
        const SizedBox(height: AanganSpace.md),
        Text(t.passShareHelp, textAlign: TextAlign.center, style: const TextStyle(color: AanganColors.ink2)),
      ]),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: message));
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(t.copied)));
            }
          },
          child: Text(t.copyMessage),
        ),
        FilledButton(key: const Key('pass-done'), onPressed: () => Navigator.pop(context), child: Text(t.save)),
      ],
    );
  }
}

/// Codes still usable, with cancel (top of the Visitors tab).
class ActivePasses extends ConsumerWidget {
  const ActivePasses({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final passes = ref.watch(passesProvider(unitId)).value ?? const [];
    if (passes.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t.activePasses, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      for (final p in passes)
        ListTile(
          key: Key('pass-${p.guestName}'),
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
              backgroundColor: AanganColors.brandTint, foregroundColor: AanganColors.brand, child: Icon(Icons.qr_code_2)),
          title: Text('${p.guestName} · ${p.code}', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text([
            p.maxUses == null ? t.passAnyVisits : t.passOneVisit,
            t.validUntil(visitTime(context, p.validUntil)),
          ].join(' · ')),
          trailing: IconButton(
            tooltip: t.cancelPass,
            icon: const Icon(Icons.cancel_outlined),
            onPressed: () async {
              if (await runAction(context, () => ref.read(residentRepositoryProvider).revokePass(p.id))) {
                ref.invalidate(passesProvider(unitId));
              }
            },
          ),
        ),
      const Divider(),
    ]);
  }
}
