import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gate/visit_widgets.dart';
import '../guard/new_visitor_screen.dart' show photoCaptureProvider;

final ticketsProvider = StreamProvider.autoDispose.family<List<Ticket>, String>(
    (ref, societyId) => ref.watch(communityRepositoryProvider).watchTickets(societyId));
final _categoriesProvider = FutureProvider.autoDispose
    .family<List<TicketCategory>, String>((ref, s) => ref.watch(communityRepositoryProvider).categories(s));
final _commentsProvider = FutureProvider.autoDispose
    .family<List<TicketComment>, String>((ref, id) => ref.watch(communityRepositoryProvider).comments(id));

Color ticketColor(Ticket t) => t.overdue
    ? AanganColors.danger
    : switch (t.status) {
        TicketStatus.resolved || TicketStatus.closed => AanganColors.success,
        _ => AanganColors.warning,
      };

/// The resident's complaints (FR-HELP-01/03; ResidentHelpdesk board).
class HelpdeskTab extends ConsumerWidget {
  const HelpdeskTab({super.key, required this.societyId, required this.unitId});
  final String societyId;
  final String? unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final tickets = ref.watch(ticketsProvider(societyId));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('raise-ticket'),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => RaiseTicketScreen(societyId: societyId, unitId: unitId))),
        icon: const Icon(Icons.add),
        label: Text(t.raiseComplaint),
      ),
      body: switch (tickets) {
        AsyncData(:final value) when value.isEmpty => Center(child: Text(t.noComplaints)),
        AsyncData(:final value) => ListView(padding: const EdgeInsets.only(bottom: 96), children: [
            for (final tk in value)
              ListTile(
                key: Key('ticket-${tk.number}'),
                leading: CircleAvatar(
                    backgroundColor: ticketColor(tk).withValues(alpha: 0.12),
                    foregroundColor: ticketColor(tk),
                    child: Text('#${tk.number}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                title: Text('${tk.category} · ${tk.unitLabel ?? tk.location ?? t.whereCommon}'),
                subtitle: Text(tk.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text(tk.overdue ? t.overdueLabel : t.ticketStatusName(tk.status),
                    style: TextStyle(color: ticketColor(tk), fontWeight: FontWeight.w600)),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => TicketScreen(societyId: societyId, ticketId: tk.id))),
              ),
          ]),
        AsyncError() => Center(child: Text(t.loadFailed)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class RaiseTicketScreen extends ConsumerStatefulWidget {
  const RaiseTicketScreen({super.key, required this.societyId, required this.unitId});
  final String societyId;
  final String? unitId;

  @override
  ConsumerState<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends ConsumerState<RaiseTicketScreen> {
  final _description = TextEditingController();
  final _location = TextEditingController();
  String? _category;
  late bool _myFlat = widget.unitId != null;
  final List<List<int>> _photos = [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context);
    if (_category == null) return setState(() => _error = '${t.categoryLabel} ${t.requiredField}');
    if (_description.text.trim().isEmpty) return setState(() => _error = '${t.describeProblem}: ${t.requiredField}');
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ticket = await ref.read(communityRepositoryProvider).raise(widget.societyId,
          unitId: _myFlat ? widget.unitId : null,
          categoryId: _category!,
          description: _description.text.trim(),
          location: _myFlat ? null : _location.text.trim(),
          photos: _photos);
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.complaintRaised(ticket.number))));
    } on SocietyRepositoryException catch (e) {
      setState(() {
        _error = t.actionFailed(e.message);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(_categoriesProvider(widget.societyId)).value ?? const <TicketCategory>[];
    const gap = SizedBox(height: AanganSpace.lg);
    return Scaffold(
      appBar: AppBar(title: Text(t.raiseComplaint)),
      body: ListView(padding: const EdgeInsets.all(AanganSpace.lg), children: [
        Text(t.categoryLabel, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AanganSpace.sm),
        Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
          for (final c in categories)
            ChoiceChip(
              key: Key('category-${c.name}'),
              label: Text(c.name),
              selected: _category == c.id,
              onSelected: (_) => setState(() => _category = c.id),
            ),
        ]),
        gap,
        if (widget.unitId != null) ...[
          Text(t.whereLabel, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AanganSpace.sm),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(t.whereMyFlat)),
              ButtonSegment(value: false, label: Text(t.whereCommon)),
            ],
            selected: {_myFlat},
            onSelectionChanged: (s) => setState(() => _myFlat = s.single),
          ),
          gap,
        ],
        if (!_myFlat) ...[
          TextField(key: const Key('ticket-location'), controller: _location, decoration: InputDecoration(labelText: t.locationLabel)),
          gap,
        ],
        TextField(
          key: const Key('ticket-description'),
          controller: _description,
          maxLines: 4,
          decoration: InputDecoration(labelText: t.describeProblem),
        ),
        gap,
        Row(children: [
          OutlinedButton.icon(
            key: const Key('ticket-photo'),
            onPressed: _photos.length >= 3
                ? null
                : () async {
                    final p = await ref.read(photoCaptureProvider).take();
                    if (p != null) setState(() => _photos.add(p));
                  },
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(t.addPhoto),
          ),
          const SizedBox(width: AanganSpace.md),
          if (_photos.isNotEmpty) Text(t.photosCount(_photos.length)),
        ]),
        if (_error != null) ...[gap, Text(_error!, style: const TextStyle(color: AanganColors.danger))],
        const SizedBox(height: AanganSpace.xl),
        FilledButton(key: const Key('submit-ticket'), onPressed: _busy ? null : _submit, child: Text(t.submitComplaint)),
      ]),
    );
  }
}

/// One complaint: where it stands, the thread, and the resident's answer
/// once it is resolved (confirm with a rating, or reopen).
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.societyId, required this.ticketId});
  final String societyId;
  final String ticketId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      ref.invalidate(_commentsProvider(widget.ticketId));
    } on SocietyRepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
  }

  Future<void> _confirmFixed() async {
    final t = AppLocalizations.of(context);
    var rating = 5;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(t.rateService),
          content: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                key: Key('star-$i'),
                onPressed: () => set(() => rating = i),
                icon: Icon(i <= rating ? Icons.star : Icons.star_border, color: AanganColors.warning),
              ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(key: const Key('confirm-fixed'), onPressed: () => Navigator.pop(context, true), child: Text(t.fixedButton)),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _run(() => ref.read(communityRepositoryProvider).act(widget.ticketId, TicketAction.close, rating: rating));
    }
  }

  Future<void> _reopen() async {
    final note = await showDialog<String>(context: context, builder: (_) => const _ReopenDialog());
    if (note != null) {
      await _run(() => ref.read(communityRepositoryProvider).act(widget.ticketId, TicketAction.reopen, note: note));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final tickets = ref.watch(ticketsProvider(widget.societyId)).value ?? const <Ticket>[];
    final tk = tickets.where((x) => x.id == widget.ticketId).firstOrNull;
    if (tk == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final comments = ref.watch(_commentsProvider(widget.ticketId)).value ?? const <TicketComment>[];
    final date = MaterialLocalizations.of(context).formatShortDate;
    return Scaffold(
      appBar: AppBar(title: Text('#${tk.number} · ${tk.category}')),
      body: ListView(padding: const EdgeInsets.all(AanganSpace.lg), children: [
        Text(tk.overdue ? t.overdueLabel : t.ticketStatusName(tk.status),
            key: const Key('ticket-status'), style: TextStyle(color: ticketColor(tk), fontSize: 18, fontWeight: FontWeight.w700)),
        if (tk.status.active) Text(t.dueBy('${date(tk.slaDueAt)} ${visitTime(context, tk.slaDueAt)}')),
        const SizedBox(height: AanganSpace.md),
        Text(tk.description, style: const TextStyle(fontSize: 16)),
        if (tk.photoPaths.isNotEmpty) Text(t.photosCount(tk.photoPaths.length), style: const TextStyle(color: AanganColors.ink3)),
        if (tk.status == TicketStatus.resolved) ...[
          const SizedBox(height: AanganSpace.lg),
          Row(children: [
            Expanded(child: FilledButton(key: const Key('fixed'), onPressed: _confirmFixed, child: Text(t.fixedButton))),
            const SizedBox(width: AanganSpace.md),
            Expanded(child: OutlinedButton(key: const Key('not-fixed'), onPressed: _reopen, child: Text(t.notFixedButton))),
          ]),
        ],
        const Divider(height: AanganSpace.xxl),
        for (final c in comments)
          c.event
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AanganSpace.xs),
                  child: Text('• ${c.body} · ${visitTime(context, c.createdAt)}',
                      style: const TextStyle(color: AanganColors.ink3, fontStyle: FontStyle.italic)),
                )
              : ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(c.body),
                  subtitle: Text('${c.mine ? t.you : t.societyOffice} · ${visitTime(context, c.createdAt)}'),
                ),
        if (tk.status != TicketStatus.closed)
          Row(children: [
            Expanded(
              child: TextField(key: const Key('comment'), controller: _comment, decoration: InputDecoration(hintText: t.commentHint)),
            ),
            IconButton(
              key: const Key('send-comment'),
              icon: const Icon(Icons.send),
              onPressed: () async {
                final text = _comment.text.trim();
                if (text.isEmpty) return;
                await _run(() => ref.read(communityRepositoryProvider).comment(widget.ticketId, text));
                _comment.clear();
              },
            ),
          ]),
      ]),
    );
  }
}

/// Asks what is still wrong. Owns its text controller, so nothing is used
/// after it is disposed while the dialog animates away.
class _ReopenDialog extends StatefulWidget {
  const _ReopenDialog();

  @override
  State<_ReopenDialog> createState() => _ReopenDialogState();
}

class _ReopenDialogState extends State<_ReopenDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.notFixedButton),
      content: TextField(key: const Key('reopen-note'), controller: _note, decoration: InputDecoration(labelText: t.whatIsWrong)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(key: const Key('confirm-reopen'), onPressed: () => Navigator.pop(context, _note.text), child: Text(t.publish)),
      ],
    );
  }
}
