import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'flat_providers.dart';

/// Bottom sheets for adding people, vehicles and pets to a flat.

Future<void> _sheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
            AanganSpace.xl, 0, AanganSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AanganSpace.xl),
        child: SingleChildScrollView(child: child),
      ),
    );

Future<void> showAddPersonSheet(BuildContext context, WidgetRef ref,
        {required String unitId, required List<MemberRole> roles}) =>
    _sheet(context, _AddPersonForm(unitId: unitId, roles: roles));

Future<void> showAddVehicleSheet(BuildContext context, WidgetRef ref, {required String societyId, required String unitId}) =>
    _sheet(context, _AddVehicleForm(societyId: societyId, unitId: unitId));

Future<void> showAddPetSheet(BuildContext context, WidgetRef ref, {required String societyId, required String unitId}) =>
    _sheet(context, _AddPetForm(societyId: societyId, unitId: unitId));

class _AddPersonForm extends ConsumerStatefulWidget {
  const _AddPersonForm({required this.unitId, required this.roles});
  final String unitId;
  final List<MemberRole> roles;

  @override
  ConsumerState<_AddPersonForm> createState() => _AddPersonFormState();
}

class _AddPersonFormState extends ConsumerState<_AddPersonForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  late MemberRole _role = widget.roles.last; // family is the common case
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
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var state = InviteState.pending;
    final ok = await runAction(context, () async {
      state = await ref.read(residentRepositoryProvider).addPerson(widget.unitId,
          phone: normalizeIndianMobile(_phone.text)!, role: _role, name: _name.text.trim());
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref.invalidate(unitPeopleProvider(widget.unitId));
    navigator.pop();
    messenger..hideCurrentSnackBar()..showSnackBar(
        SnackBar(content: Text(state == InviteState.awaitingApproval ? t.personAwaiting : t.personAdded)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.addPerson, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AanganSpace.lg),
        if (widget.roles.length > 1) ...[
          Text(t.addingAs),
          const SizedBox(height: AanganSpace.sm),
          SegmentedButton<MemberRole>(
            segments: [for (final r in widget.roles) ButtonSegment(value: r, label: Text(t.roleName(r)))],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.single),
          ),
          const SizedBox(height: AanganSpace.lg),
        ],
        TextFormField(
          key: const Key('person-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: t.nameOptional),
        ),
        const SizedBox(height: AanganSpace.lg),
        TextFormField(
          key: const Key('person-phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')), LengthLimitingTextInputFormatter(15)],
          decoration: InputDecoration(labelText: t.phoneLabel, prefixText: '+91 '),
          validator: (v) => normalizeIndianMobile(v ?? '') == null ? t.invalidPhone : null,
        ),
        const SizedBox(height: AanganSpace.xl),
        FilledButton(key: const Key('save-person'), onPressed: _busy ? null : _save, child: Text(t.save)),
      ]),
    );
  }
}

class _AddVehicleForm extends ConsumerStatefulWidget {
  const _AddVehicleForm({required this.societyId, required this.unitId});
  final String societyId;
  final String unitId;

  @override
  ConsumerState<_AddVehicleForm> createState() => _AddVehicleFormState();
}

class _AddVehicleFormState extends ConsumerState<_AddVehicleForm> {
  final _form = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _make = TextEditingController();
  final _colour = TextEditingController();
  final _slot = TextEditingController();
  VehicleKind _kind = VehicleKind.car;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_number, _make, _colour, _slot]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => ref.read(residentRepositoryProvider).addVehicle(widget.societyId, widget.unitId,
          number: normalizeVehicleNumber(_number.text)!,
          kind: _kind,
          makeModel: _opt(_make),
          colour: _opt(_colour),
          parkingSlot: _opt(_slot)),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref.invalidate(vehiclesProvider(widget.unitId));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.addVehicle, style: Theme.of(context).textTheme.titleLarge),
        gap,
        SegmentedButton<VehicleKind>(
          segments: [for (final k in VehicleKind.values) ButtonSegment(value: k, label: Text(t.vehicleKindName(k)))],
          selected: {_kind},
          onSelectionChanged: (s) => setState(() => _kind = s.single),
        ),
        gap,
        TextFormField(
          key: const Key('vehicle-number'),
          controller: _number,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: t.vehicleNumber, hintText: 'MH 12 AB 1234'),
          validator: (v) => normalizeVehicleNumber(v ?? '') == null ? t.vehicleInvalid : null,
        ),
        gap,
        TextFormField(controller: _make, decoration: InputDecoration(labelText: t.makeModel)),
        gap,
        TextFormField(controller: _colour, decoration: InputDecoration(labelText: t.colour)),
        gap,
        TextFormField(controller: _slot, decoration: InputDecoration(labelText: t.parkingSlot)),
        const SizedBox(height: AanganSpace.xl),
        FilledButton(key: const Key('save-vehicle'), onPressed: _busy ? null : _save, child: Text(t.save)),
      ]),
    );
  }
}

class _AddPetForm extends ConsumerStatefulWidget {
  const _AddPetForm({required this.societyId, required this.unitId});
  final String societyId;
  final String unitId;

  @override
  ConsumerState<_AddPetForm> createState() => _AddPetFormState();
}

class _AddPetFormState extends ConsumerState<_AddPetForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  String _species = 'dog';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => ref.read(residentRepositoryProvider).addPet(widget.societyId, widget.unitId,
          name: _name.text.trim(), species: _species, breed: _breed.text.trim().isEmpty ? null : _breed.text.trim()),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref.invalidate(petsProvider(widget.unitId));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const gap = SizedBox(height: AanganSpace.lg);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.addPet, style: Theme.of(context).textTheme.titleLarge),
        gap,
        SegmentedButton<String>(
          segments: [for (final s in const ['dog', 'cat', 'other']) ButtonSegment(value: s, label: Text(t.speciesName(s)))],
          selected: {_species},
          onSelectionChanged: (s) => setState(() => _species = s.single),
        ),
        gap,
        TextFormField(
          key: const Key('pet-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: t.petName),
          validator: (v) => (v ?? '').trim().isEmpty ? t.requiredField : null,
        ),
        gap,
        TextFormField(controller: _breed, decoration: InputDecoration(labelText: t.breed)),
        const SizedBox(height: AanganSpace.xl),
        FilledButton(key: const Key('save-pet'), onPressed: _busy ? null : _save, child: Text(t.save)),
      ]),
    );
  }
}
