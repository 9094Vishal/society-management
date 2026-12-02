import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'visit_widgets.dart';

final alertsProvider = StreamProvider.autoDispose.family<List<Alert>, String>(
    (ref, societyId) => ref.watch(gateRepositoryProvider).watchAlerts(societyId));

/// Open SOS and alarms, live (FR-GATE-07). Guards get "On my way" and
/// "Resolved"; the resident who raised an SOS sees its progress and can
/// call it off. Database rules decide who sees which alert.
class AlertsPanel extends ConsumerWidget {
  const AlertsPanel({super.key, required this.societyId, required this.responder});
  final String societyId;

  /// Guard (or committee) view, with actions.
  final bool responder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final open = (ref.watch(alertsProvider(societyId)).value ?? const <Alert>[]).where((a) => a.open).toList();
    if (open.isEmpty) return const SizedBox.shrink();
    final repo = ref.read(gateRepositoryProvider);

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
      } on SocietyRepositoryException catch (e) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
      }
    }

    return Column(children: [
      for (final a in open)
        Container(
          key: Key('alert-${a.kind.name}-${a.unitLabel ?? 'society'}'),
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(AanganSpace.lg, AanganSpace.sm, AanganSpace.lg, 0),
          padding: const EdgeInsets.all(AanganSpace.md),
          decoration: BoxDecoration(color: AanganColors.danger, borderRadius: BorderRadius.circular(AanganRadius.md)),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Row(children: [
              Icon(switch (a.kind) {
                AlertKind.fire => Icons.local_fire_department,
                AlertKind.medical => Icons.medical_services,
                AlertKind.security => Icons.shield,
                AlertKind.sos => Icons.sos,
              }, color: Colors.white, size: 36),
              const SizedBox(width: AanganSpace.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    a.societyWide ? t.alertSocietyWide(t.alertKindName(a.kind)) : t.alertFrom(t.alertKindName(a.kind), a.unitLabel ?? ''),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text([visitTime(context, a.createdAt), ?a.note].join(' · ')),
                  if (!responder && a.acknowledgedAt != null) Text(t.alertAcknowledged, style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ),
              if (responder && a.acknowledgedAt == null)
                FilledButton(
                  key: Key('ack-${a.id}'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AanganColors.danger),
                  onPressed: () => run(() => repo.acknowledgeAlert(a.id)),
                  child: Text(t.acknowledge),
                ),
              if (responder)
                TextButton(
                  key: Key('resolve-${a.id}'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => run(() => repo.resolveAlert(a.id)),
                  child: Text(t.resolve),
                ),
              if (!responder && !a.societyWide)
                TextButton(
                  key: Key('cancel-alert-${a.id}'),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: () => run(() => repo.resolveAlert(a.id)),
                  child: Text(t.cancelAlert),
                ),
            ]),
          ),
        ),
    ]);
  }
}

/// Choose what kind of emergency, add a note, send (resident SOS or guard alarm).
Future<void> showAlertSheet(
  BuildContext context, {
  required List<AlertKind> kinds,
  required Future<void> Function(AlertKind kind, String? note) send,
  required String title,
  String? help,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(AanganSpace.xl, 0, AanganSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AanganSpace.xl),
        child: _AlertForm(kinds: kinds, send: send, title: title, help: help),
      ),
    );

class _AlertForm extends StatefulWidget {
  const _AlertForm({required this.kinds, required this.send, required this.title, this.help});
  final List<AlertKind> kinds;
  final Future<void> Function(AlertKind kind, String? note) send;
  final String title;
  final String? help;

  @override
  State<_AlertForm> createState() => _AlertFormState();
}

class _AlertFormState extends State<_AlertForm> {
  late AlertKind _kind = widget.kinds.first;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
      if (widget.help != null) Text(widget.help!, style: const TextStyle(color: AanganColors.ink2)),
      const SizedBox(height: AanganSpace.lg),
      Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
        for (final k in widget.kinds)
          ChoiceChip(
            key: Key('alert-kind-${k.name}'),
            label: Text(t.alertKindName(k), style: const TextStyle(fontSize: 18)),
            selected: _kind == k,
            onSelected: (_) => setState(() => _kind = k),
          ),
      ]),
      const SizedBox(height: AanganSpace.lg),
      TextField(controller: _note, decoration: InputDecoration(labelText: t.alarmNote)),
      const SizedBox(height: AanganSpace.xl),
      FilledButton.icon(
        key: const Key('send-alert'),
        style: FilledButton.styleFrom(backgroundColor: AanganColors.danger),
        onPressed: _busy
            ? null
            : () async {
                setState(() => _busy = true);
                final navigator = Navigator.of(context);
                await widget.send(_kind, _note.text.trim().isEmpty ? null : _note.text.trim());
                navigator.pop();
              },
        icon: const Icon(Icons.campaign),
        label: Text(t.sendAlarm, style: const TextStyle(fontSize: 18)),
      ),
    ]);
  }
}
