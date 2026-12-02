import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final gatesProvider =
    FutureProvider.family<List<Gate>, String>((ref, societyId) => ref.watch(societyRepositoryProvider).gates(societyId));

final retentionProvider = FutureProvider.family<({int visits, int photos}), String>(
    (ref, societyId) => ref.watch(societyRepositoryProvider).retention(societyId));

/// Gates and what each lets in (FR-GATE-05), and how long visitor records
/// and photos are kept (FR-GATE-09).
class GatesPage extends ConsumerWidget {
  const GatesPage({super.key, required this.societyId});
  final String societyId;

  Future<void> _save(BuildContext context, WidgetRef ref, Gate gate) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(societyRepositoryProvider).saveGate(societyId, gate);
      ref.invalidate(gatesProvider(societyId));
    } on SocietyRepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final gates = ref.watch(gatesProvider(societyId)).value ?? const <Gate>[];
    return ListView(
      padding: const EdgeInsets.all(AanganSpace.xl),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AanganSpace.lg,
          runSpacing: AanganSpace.md,
          children: [
            Text(t.adminGates, style: Theme.of(context).textTheme.headlineSmall),
            FilledButton.icon(
              key: const Key('add-gate'),
              onPressed: () async {
                final gate = await showDialog<Gate>(context: context, builder: (_) => const _GateDialog());
                if (gate != null && context.mounted) await _save(context, ref, gate);
              },
              icon: const Icon(Icons.add),
              label: Text(t.addGate),
            ),
          ],
        ),
        const SizedBox(height: AanganSpace.lg),
        for (final g in gates)
          Card(
            key: Key('gate-${g.name}'),
            child: Padding(
              padding: const EdgeInsets.all(AanganSpace.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${g.name} · ${t.gateKindName(g.kind)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                  Text(t.gateOpen),
                  Switch(
                    key: Key('gate-open-${g.name}'),
                    value: g.active,
                    onChanged: (v) => _save(context, ref, g.copyWith(active: v)),
                  ),
                ]),
                Text(t.gateTakes, style: const TextStyle(color: AanganColors.ink2)),
                Wrap(spacing: AanganSpace.sm, children: [
                  for (final k in VisitKind.values)
                    FilterChip(
                      key: Key('gate-${g.name}-${k.name}'),
                      label: Text(t.visitKindName(k)),
                      selected: g.allowedKinds.contains(k),
                      onSelected: (on) {
                        final kinds = on ? [...g.allowedKinds, k] : g.allowedKinds.where((x) => x != k).toList();
                        if (kinds.isNotEmpty) _save(context, ref, g.copyWith(allowedKinds: kinds));
                      },
                    ),
                ]),
                SwitchListTile(
                  key: Key('gate-vehicles-${g.name}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.gateVehicles),
                  value: g.allowsVehicles,
                  onChanged: (v) => _save(context, ref, g.copyWith(allowsVehicles: v)),
                ),
              ]),
            ),
          ),
        const SizedBox(height: AanganSpace.xl),
        _RetentionCard(societyId: societyId),
      ],
    );
  }
}

class _GateDialog extends StatefulWidget {
  const _GateDialog();

  @override
  State<_GateDialog> createState() => _GateDialogState();
}

class _GateDialogState extends State<_GateDialog> {
  final _name = TextEditingController();
  String _kind = 'pedestrian';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.addGate),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(key: const Key('gate-name'), controller: _name, decoration: InputDecoration(labelText: t.gateName)),
        const SizedBox(height: AanganSpace.lg),
        DropdownButtonFormField<String>(
          initialValue: _kind,
          items: [
            for (final k in const ['main', 'pedestrian', 'service', 'vehicle'])
              DropdownMenuItem(value: k, child: Text(t.gateKindName(k))),
          ],
          onChanged: (v) => setState(() => _kind = v ?? 'main'),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          key: const Key('save-gate'),
          onPressed: () {
            if (_name.text.trim().isEmpty) return;
            // Sensible starting rules per kind; the committee can change them after.
            Navigator.pop(
              context,
              Gate(
                id: '',
                name: _name.text.trim(),
                kind: _kind,
                allowedKinds: _kind == 'service'
                    ? const [VisitKind.delivery, VisitKind.service, VisitKind.dailyHelp]
                    : VisitKind.values,
                allowsVehicles: _kind != 'pedestrian',
              ),
            );
          },
          child: Text(t.save),
        ),
      ],
    );
  }
}

class _RetentionCard extends ConsumerWidget {
  const _RetentionCard({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final r = ref.watch(retentionProvider(societyId)).value;
    if (r == null) return const SizedBox.shrink();

    Future<void> set({int? visits, int? photos}) async {
      await ref.read(societyRepositoryProvider).setRetention(societyId, visits: visits ?? r.visits, photos: photos ?? r.photos);
      ref.invalidate(retentionProvider(societyId));
    }

    Widget choice(String label, Key key, int value, List<int> options, void Function(int) onChanged) => Row(children: [
          Expanded(child: Text(label)),
          DropdownButton<int>(
            key: key,
            value: value,
            items: [for (final d in options) DropdownMenuItem(value: d, child: Text(t.daysCount(d)))],
            onChanged: (v) => v == null ? null : onChanged(v),
          ),
        ]);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.retentionTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text(t.retentionHelp, style: const TextStyle(color: AanganColors.ink2)),
          const SizedBox(height: AanganSpace.md),
          // Limits match the database: records 30–365 days, photos 7–90 (NFR-15).
          choice(t.retentionVisits, const Key('retention-visits'), r.visits, const [30, 90, 180, 365], (v) => set(visits: v)),
          choice(t.retentionPhotos, const Key('retention-photos'), r.photos, const [7, 30, 60, 90], (v) => set(photos: v)),
        ]),
      ),
    );
  }
}
