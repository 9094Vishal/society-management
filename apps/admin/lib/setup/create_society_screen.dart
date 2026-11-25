import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First screen for someone who manages no society yet (FR-SET-01).
class CreateSocietyScreen extends ConsumerStatefulWidget {
  const CreateSocietyScreen({super.key});

  @override
  ConsumerState<CreateSocietyScreen> createState() => _CreateSocietyScreenState();
}

class _CreateSocietyScreenState extends ConsumerState<CreateSocietyScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _legalName = TextEditingController();
  final _registration = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  String _state = 'MH';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _legalName, _registration, _city, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(societyRepositoryProvider);
      final id = await repo.createSociety(NewSociety(
        name: _name.text,
        stateCode: _state,
        city: _city.text,
        legalName: _legalName.text,
        registrationNumber: _registration.text,
        address: _address.text,
      ));
      ref.invalidate(membershipsProvider);
      final memberships = await ref.read(membershipsProvider.future);
      ref.read(activeMembershipProvider.notifier).select(memberships.firstWhere((m) => m.societyId == id));
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? t.requiredField : null;
    const gap = SizedBox(height: AanganSpace.lg);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appName, style: const TextStyle(color: AanganColors.brand, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: t.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(AanganSpace.xl),
              children: [
                Text(t.setupTitle, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: AanganSpace.sm),
                Text(t.setupIntro, style: const TextStyle(color: AanganColors.ink2)),
                const SizedBox(height: AanganSpace.xl),
                TextFormField(
                  key: const Key('society-name'),
                  controller: _name,
                  decoration: InputDecoration(labelText: t.societyName),
                  validator: required,
                ),
                gap,
                DropdownButtonFormField<String>(
                  key: const Key('society-state'),
                  initialValue: _state,
                  decoration: InputDecoration(labelText: t.stateLabel),
                  items: [
                    DropdownMenuItem(value: 'MH', child: Text(t.stateMH)),
                    DropdownMenuItem(value: 'GJ', child: Text(t.stateGJ)),
                  ],
                  onChanged: (v) => setState(() => _state = v ?? 'MH'),
                ),
                gap,
                TextFormField(
                  key: const Key('society-city'),
                  controller: _city,
                  decoration: InputDecoration(labelText: t.city),
                  validator: required,
                ),
                gap,
                TextFormField(controller: _legalName, decoration: InputDecoration(labelText: t.legalName)),
                gap,
                TextFormField(controller: _registration, decoration: InputDecoration(labelText: t.registrationNumber)),
                gap,
                TextFormField(
                  controller: _address,
                  decoration: InputDecoration(labelText: t.address),
                  maxLines: 2,
                ),
                if (_error != null) ...[
                  gap,
                  Text(_error!, style: const TextStyle(color: AanganColors.danger)),
                ],
                const SizedBox(height: AanganSpace.xl),
                FilledButton(
                  key: const Key('create-society'),
                  onPressed: _busy ? null : _submit,
                  child: Text(t.createSociety),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
