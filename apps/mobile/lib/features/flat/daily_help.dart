import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gate/visit_widgets.dart';
import 'flat_providers.dart';

/// Deliveries rule and daily help, on the My flat screen (FR-GATE-03/04).
class DeliveryRuleSection extends ConsumerWidget {
  const DeliveryRuleSection({super.key, required this.unitId, required this.canChange});
  final String unitId;
  final bool canChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final rule = ref.watch(deliveryRuleProvider(unitId)).value;
    if (rule == null) return const SizedBox(height: AanganTouch.min);
    return RadioGroup<DeliveryRule>(
      groupValue: rule,
      onChanged: (r) async {
        if (r == null || !canChange) return;
        if (await runAction(context, () => ref.read(residentRepositoryProvider).setDeliveryRule(unitId, r))) {
          ref.invalidate(deliveryRuleProvider(unitId));
        }
      },
      child: Column(children: [
        for (final r in DeliveryRule.values)
          RadioListTile<DeliveryRule>(
            key: Key('rule-${r.dbName}'),
            value: r,
            enabled: canChange,
            title: Text(t.deliveryRuleName(r)),
          ),
      ]),
    );
  }
}

class DailyHelpSection extends ConsumerWidget {
  const DailyHelpSection({super.key, required this.unitId});
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final staff = ref.watch(dailyHelpProvider(unitId));
    return switch (staff) {
      AsyncData(:final value) when value.isEmpty => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg),
          child: Text(t.noDailyHelp, style: const TextStyle(color: AanganColors.ink3)),
        ),
      AsyncData(:final value) => Column(children: [
          for (final s in value)
            ListTile(
              key: Key('staff-${s.fullName}'),
              leading: const CircleAvatar(
                  backgroundColor: AanganColors.brandTint, foregroundColor: AanganColors.brand, child: Icon(Icons.badge_outlined)),
              title: Text(s.fullName),
              subtitle: Text([
                t.serviceName(s.service),
                t.staffCode(s.entryCode),
                t.policeVerification(t.verificationName(s.verification)),
              ].join(' · ')),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => _Attendance(staff: s),
              ),
              trailing: IconButton(
                tooltip: t.remove,
                icon: const Icon(Icons.person_remove_outlined),
                onPressed: () async {
                  if (await runAction(context, () => ref.read(residentRepositoryProvider).removeDailyHelp(s.id, unitId))) {
                    ref.invalidate(dailyHelpProvider(unitId));
                  }
                },
              ),
            ),
        ]),
      _ => const Padding(padding: EdgeInsets.all(AanganSpace.lg), child: LinearProgressIndicator()),
    };
  }
}

class _Attendance extends ConsumerWidget {
  const _Attendance({required this.staff});
  final Staff staff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final visits = ref.watch(attendanceProvider(staff.id)).value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AanganSpace.lg, 0, AanganSpace.lg, AanganSpace.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${staff.fullName} · ${t.attendanceTitle}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AanganSpace.sm),
        if (visits == null)
          const LinearProgressIndicator()
        else if (visits.isEmpty)
          Text(t.noAttendance)
        else
          for (final v in visits.take(14))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available_outlined),
              title: Text(MaterialLocalizations.of(context).formatMediumDate(v.createdAt)),
              subtitle: Text([
                if (v.enteredAt != null) t.inAt(visitTime(context, v.enteredAt!)),
                if (v.exitedAt != null) t.outAt(visitTime(context, v.exitedAt!)),
              ].join(' · ')),
            ),
      ]),
    );
  }
}

Future<void> showAddDailyHelpSheet(BuildContext context, {required String unitId}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
            AanganSpace.xl, 0, AanganSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AanganSpace.xl),
        child: _AddDailyHelpForm(unitId: unitId),
      ),
    );

class _AddDailyHelpForm extends ConsumerStatefulWidget {
  const _AddDailyHelpForm({required this.unitId});
  final String unitId;

  @override
  ConsumerState<_AddDailyHelpForm> createState() => _AddDailyHelpFormState();
}

class _AddDailyHelpFormState extends ConsumerState<_AddDailyHelpForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _service = 'maid';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    Staff? staff;
    final ok = await runAction(context, () async {
      staff = await ref.read(residentRepositoryProvider).addDailyHelp(widget.unitId,
          name: _name.text.trim(),
          phone: _phone.text.trim().isEmpty ? null : normalizeIndianMobile(_phone.text),
          service: _service);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok || staff == null) return;
    ref.invalidate(dailyHelpProvider(widget.unitId));
    navigator.pop();
    await showDialog<void>(
      context: navigator.context,
      builder: (context) => AlertDialog(
        title: Text(staff!.fullName),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(staff!.entryCode,
              key: const Key('new-staff-code'),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: 6, color: AanganColors.brand)),
          const SizedBox(height: AanganSpace.sm),
          Text(t.staffAddedHelp(staff!.fullName, staff!.entryCode), textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: t.staffAddedHelp(staff!.fullName, staff!.entryCode))),
            child: Text(t.copyMessage),
          ),
          FilledButton(key: const Key('staff-done'), onPressed: () => Navigator.pop(context), child: Text(t.save)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.addDailyHelp, style: Theme.of(context).textTheme.titleLarge),
          gap,
          Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
            for (final s in staffServices)
              ChoiceChip(label: Text(t.serviceName(s)), selected: _service == s, onSelected: (_) => setState(() => _service = s)),
          ]),
          gap,
          TextFormField(
            key: const Key('staff-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: t.nameLabel),
            validator: (v) => (v ?? '').trim().isEmpty ? t.requiredField : null,
          ),
          gap,
          TextFormField(
            key: const Key('staff-phone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: t.phoneLabel, prefixText: '+91 '),
            validator: (v) => (v ?? '').trim().isNotEmpty && normalizeIndianMobile(v!) == null ? t.invalidPhone : null,
          ),
          const SizedBox(height: AanganSpace.xl),
          FilledButton(key: const Key('save-staff'), onPressed: _busy ? null : _save, child: Text(t.save)),
        ]),
      ),
    );
  }
}

class EmergencyContactsSection extends ConsumerWidget {
  const EmergencyContactsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final contacts = ref.watch(emergencyContactsProvider).value;
    if (contacts == null) return const SizedBox(height: AanganTouch.min);
    if (contacts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg),
        child: Text(t.noContacts, style: const TextStyle(color: AanganColors.ink3)),
      );
    }
    return Column(children: [
      for (final c in contacts)
        ListTile(
          leading: const Icon(Icons.contact_phone_outlined),
          title: Text(c.fullName),
          subtitle: Text(c.phone),
          trailing: IconButton(
            tooltip: t.remove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (await runAction(context, () => ref.read(residentRepositoryProvider).removeEmergencyContact(c.id))) {
                ref.invalidate(emergencyContactsProvider);
              }
            },
          ),
        ),
    ]);
  }
}

Future<void> showAddContactSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
            AanganSpace.xl, 0, AanganSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AanganSpace.xl),
        child: const _AddContactForm(),
      ),
    );

class _AddContactForm extends ConsumerStatefulWidget {
  const _AddContactForm();

  @override
  ConsumerState<_AddContactForm> createState() => _AddContactFormState();
}

class _AddContactFormState extends ConsumerState<_AddContactForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.addContact, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AanganSpace.lg),
        TextFormField(
          key: const Key('contact-name'),
          controller: _name,
          decoration: InputDecoration(labelText: t.nameLabel),
          validator: (v) => (v ?? '').trim().isEmpty ? t.requiredField : null,
        ),
        const SizedBox(height: AanganSpace.lg),
        TextFormField(
          key: const Key('contact-phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: t.phoneLabel, prefixText: '+91 '),
          validator: (v) => normalizeIndianMobile(v ?? '') == null ? t.invalidPhone : null,
        ),
        const SizedBox(height: AanganSpace.xl),
        FilledButton(
          key: const Key('save-contact'),
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final navigator = Navigator.of(context);
            if (await runAction(context, () => ref.read(residentRepositoryProvider)
                .addEmergencyContact(name: _name.text.trim(), phone: normalizeIndianMobile(_phone.text)!))) {
              ref.invalidate(emergencyContactsProvider);
              navigator.pop();
            }
          },
          child: Text(t.save),
        ),
      ]),
    );
  }
}
