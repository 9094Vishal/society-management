import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final adminTicketsProvider = StreamProvider.family<List<Ticket>, String>(
    (ref, s) => ref.watch(communityRepositoryProvider).watchTickets(s));
final _assigneesProvider =
    FutureProvider.family<List<Assignee>, String>((ref, s) => ref.watch(communityRepositoryProvider).assignees(s));
final _commentsProvider =
    FutureProvider.autoDispose.family<List<TicketComment>, String>((ref, id) => ref.watch(communityRepositoryProvider).comments(id));

/// Every complaint, overdue first; assign, start, resolve (FR-HELP-02/03).
class HelpdeskPage extends ConsumerWidget {
  const HelpdeskPage({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final all = ref.watch(adminTicketsProvider(societyId)).value ?? const <Ticket>[];
    final tickets = [...all]..sort((a, b) {
        if (a.overdue != b.overdue) return a.overdue ? -1 : 1;
        if (a.status.active != b.status.active) return a.status.active ? -1 : 1;
        return a.slaDueAt.compareTo(b.slaDueAt);
      });
    final when = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).add_jm();
    return ListView(padding: const EdgeInsets.all(AanganSpace.xl), children: [
      Text(t.adminHelpdesk, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: AanganSpace.lg),
      if (tickets.isEmpty) Text(t.noComplaints, style: const TextStyle(color: AanganColors.ink2)),
      if (tickets.isNotEmpty)
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              showCheckboxColumn: false,
              columns: [
                const DataColumn(label: Text('#'), numeric: true),
                DataColumn(label: Text(t.colFlat)),
                DataColumn(label: Text(t.categoryLabel)),
                DataColumn(label: Text(t.colStatus)),
                DataColumn(label: Text(t.dueDate)),
              ],
              rows: [
                for (final tk in tickets)
                  DataRow(
                    key: ValueKey('row-${tk.number}'),
                    onSelectChanged: (_) => showDialog<void>(
                        context: context, builder: (_) => _TicketDialog(societyId: societyId, ticketId: tk.id)),
                    cells: [
                      DataCell(Text('${tk.number}')),
                      DataCell(Text(tk.unitLabel ?? tk.location ?? t.whereCommon)),
                      DataCell(Text(tk.category)),
                      DataCell(Text(tk.overdue ? t.overdueLabel : t.ticketStatusName(tk.status),
                          key: Key('admin-ticket-status-${tk.number}'),
                          style: TextStyle(
                              color: tk.overdue ? AanganColors.danger : (tk.status.active ? AanganColors.warning : AanganColors.success),
                              fontWeight: FontWeight.w600))),
                      DataCell(Text(tk.status.active ? when.format(tk.slaDueAt) : '')),
                    ],
                  ),
              ],
            ),
          ),
        ),
    ]);
  }
}

class _TicketDialog extends ConsumerStatefulWidget {
  const _TicketDialog({required this.societyId, required this.ticketId});
  final String societyId;
  final String ticketId;

  @override
  ConsumerState<_TicketDialog> createState() => _TicketDialogState();
}

class _TicketDialogState extends ConsumerState<_TicketDialog> {
  final _comment = TextEditingController();
  final _note = TextEditingController();
  String? _assignee;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      ref.invalidate(_commentsProvider(widget.ticketId));
      setState(() => _error = null);
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final repo = ref.read(communityRepositoryProvider);
    final tk = (ref.watch(adminTicketsProvider(widget.societyId)).value ?? const <Ticket>[])
        .where((x) => x.id == widget.ticketId)
        .firstOrNull;
    if (tk == null) return const SizedBox.shrink();
    final assignees = ref.watch(_assigneesProvider(widget.societyId)).value ?? const <Assignee>[];
    final comments = ref.watch(_commentsProvider(widget.ticketId)).value ?? const <TicketComment>[];
    return AlertDialog(
      title: Text('#${tk.number} · ${tk.category} · ${tk.unitLabel ?? tk.location ?? t.whereCommon}'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tk.overdue ? t.overdueLabel : t.ticketStatusName(tk.status),
                key: const Key('dialog-status'), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: AanganSpace.sm),
            Text(tk.description),
            if (tk.photoPaths.isNotEmpty) Text(t.photosCount(tk.photoPaths.length)),
            const Divider(),
            for (final c in comments) Text(c.event ? '• ${c.body}' : '“${c.body}”'),
            if (tk.status.active) ...[
              const SizedBox(height: AanganSpace.md),
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: const Key('assignee'),
                    initialValue: _assignee ?? tk.assignedTo,
                    decoration: InputDecoration(labelText: t.assignTo),
                    items: [for (final a in assignees) DropdownMenuItem(value: a.userId, child: Text(a.name))],
                    onChanged: (v) => setState(() => _assignee = v),
                  ),
                ),
                const SizedBox(width: AanganSpace.md),
                FilledButton(
                  key: const Key('do-assign'),
                  onPressed: (_assignee ?? tk.assignedTo) == null
                      ? null
                      : () => _run(() => repo.act(tk.id, TicketAction.assign, assignee: _assignee ?? tk.assignedTo)),
                  child: Text(t.assignTo),
                ),
              ]),
              const SizedBox(height: AanganSpace.md),
              TextField(key: const Key('resolution'), controller: _note, decoration: InputDecoration(labelText: t.resolutionNote)),
              const SizedBox(height: AanganSpace.sm),
              Wrap(spacing: AanganSpace.sm, children: [
                OutlinedButton(
                  key: const Key('do-start'),
                  onPressed: tk.status == TicketStatus.assigned ? () => _run(() => repo.act(tk.id, TicketAction.start)) : null,
                  child: Text(t.startWork),
                ),
                FilledButton(
                  key: const Key('do-resolve'),
                  style: FilledButton.styleFrom(backgroundColor: AanganColors.success),
                  onPressed: () => _run(() => repo.act(tk.id, TicketAction.resolve, note: _note.text.trim())),
                  child: Text(t.resolveLabel),
                ),
              ]),
              const SizedBox(height: AanganSpace.md),
              Row(children: [
                Expanded(
                    child: TextField(
                        key: const Key('admin-comment'), controller: _comment, decoration: InputDecoration(hintText: t.commentHint))),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    if (_comment.text.trim().isEmpty) return;
                    await _run(() => repo.comment(tk.id, _comment.text.trim()));
                    _comment.clear();
                  },
                ),
              ]),
            ],
            if (_error != null) Text(_error!, style: const TextStyle(color: AanganColors.danger)),
          ]),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.done))],
    );
  }
}

/// Dashboard tiles for the helpdesk.
class HelpdeskTiles extends ConsumerWidget {
  const HelpdeskTiles({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tickets = ref.watch(adminTicketsProvider(societyId)).value ?? const <Ticket>[];
    final tiles = [
      (t.kpiOpenComplaints, '${tickets.where((x) => x.status.active).length}', const Key('kpi-open-complaints')),
      (t.kpiOverdueComplaints, '${tickets.where((x) => x.overdue).length}', const Key('kpi-overdue-complaints')),
    ];
    return Wrap(spacing: AanganSpace.lg, runSpacing: AanganSpace.lg, children: [
      for (final (label, value, key) in tiles)
        SizedBox(
          width: 260,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AanganSpace.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(color: AanganColors.ink2)),
                const SizedBox(height: AanganSpace.sm),
                Text(value, key: key, style: Theme.of(context).textTheme.headlineMedium),
              ]),
            ),
          ),
        ),
    ]);
  }
}
