import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final _noticesProvider = StreamProvider.family<List<Notice>, String>(
    (ref, s) => ref.watch(communityRepositoryProvider).watchNotices(s));
final _blocksProvider =
    FutureProvider.autoDispose.family<List<Block>, String>((ref, s) => ref.watch(communityRepositoryProvider).blocks(s));
final _statsProvider =
    FutureProvider.family<Map<String, NoticeStats>, String>((ref, s) => ref.watch(communityRepositoryProvider).noticeStats(s));

/// Notices with audience and read receipts, and the emergency broadcast
/// (FR-COM-01, FR-COM-04).
class NoticesPage extends ConsumerWidget {
  const NoticesPage({super.key, required this.societyId});
  final String societyId;

  Future<void> _publish(BuildContext context, WidgetRef ref, NewNotice n) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(communityRepositoryProvider).publish(societyId, n);
      ref.invalidate(_statsProvider(societyId));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.noticeSent)));
    } on SocietyRepositoryException catch (e) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final notices = ref.watch(_noticesProvider(societyId)).value ?? const <Notice>[];
    final stats = ref.watch(_statsProvider(societyId)).value ?? const <String, NoticeStats>{};
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format;
    return ListView(padding: const EdgeInsets.all(AanganSpace.xl), children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AanganSpace.lg,
        runSpacing: AanganSpace.md,
        children: [
          Text(t.noticesTitle, style: Theme.of(context).textTheme.headlineSmall),
          Wrap(spacing: AanganSpace.md, children: [
            OutlinedButton.icon(
              key: const Key('emergency'),
              style: OutlinedButton.styleFrom(foregroundColor: AanganColors.danger),
              onPressed: () async {
                final n = await showDialog<NewNotice>(
                    context: context, builder: (_) => _NoticeDialog(societyId: societyId, emergency: true));
                if (n != null && context.mounted) await _publish(context, ref, n);
              },
              icon: const Icon(Icons.campaign),
              label: Text(t.emergencyBroadcast),
            ),
            FilledButton.icon(
              key: const Key('new-notice'),
              onPressed: () async {
                final n = await showDialog<NewNotice>(context: context, builder: (_) => _NoticeDialog(societyId: societyId));
                if (n != null && context.mounted) await _publish(context, ref, n);
              },
              icon: const Icon(Icons.add),
              label: Text(t.newNotice),
            ),
          ]),
        ],
      ),
      const SizedBox(height: AanganSpace.lg),
      if (notices.isEmpty) Text(t.noNotices, style: const TextStyle(color: AanganColors.ink2)),
      for (final n in notices)
        Card(
          key: Key('admin-notice-${n.title}'),
          child: ListTile(
            leading: Icon(n.emergency ? Icons.campaign : (n.pinned ? Icons.push_pin : Icons.article_outlined),
                color: n.emergency ? AanganColors.danger : AanganColors.brand),
            title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text([
              date(n.publishedAt),
              if (n.emergency) t.emergencyLabel,
              if (n.pinned && !n.emergency) t.pinnedLabel,
              if (n.audienceBlocks != null || n.audienceRoles != null) t.audienceRoles,
            ].join(' · ')),
            trailing: stats[n.id] == null
                ? null
                : Text(t.readCount(stats[n.id]!.read, stats[n.id]!.audience), key: Key('reads-${n.title}')),
          ),
        ),
    ]);
  }
}

class _NoticeDialog extends ConsumerStatefulWidget {
  const _NoticeDialog({required this.societyId, this.emergency = false});
  final String societyId;
  final bool emergency;

  @override
  ConsumerState<_NoticeDialog> createState() => _NoticeDialogState();
}

class _NoticeDialogState extends ConsumerState<_NoticeDialog> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _audience = 'everyone';
  final Set<String> _blocks = {};
  final Set<MemberRole> _roles = {};
  bool _pinned = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final blocks = ref.watch(_blocksProvider(widget.societyId)).value ?? const <Block>[];
    const gap = SizedBox(height: AanganSpace.lg);
    return AlertDialog(
      title: Text(widget.emergency ? t.emergencyBroadcast : t.newNotice,
          style: TextStyle(color: widget.emergency ? AanganColors.danger : null)),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.emergency) Text(t.emergencyHelp, style: const TextStyle(color: AanganColors.danger)),
            TextField(key: const Key('notice-title'), controller: _title, decoration: InputDecoration(labelText: t.noticeTitleLabel)),
            gap,
            TextField(
                key: const Key('notice-body'),
                controller: _body,
                maxLines: 4,
                decoration: InputDecoration(labelText: t.noticeBodyLabel)),
            if (!widget.emergency) ...[
              gap,
              Text(t.audienceLabel),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'everyone', label: Text(t.audienceEveryone)),
                  ButtonSegment(value: 'blocks', label: Text(t.audienceBlocks)),
                  ButtonSegment(value: 'roles', label: Text(t.audienceRoles)),
                ],
                selected: {_audience},
                onSelectionChanged: (s) => setState(() => _audience = s.single),
              ),
              if (_audience == 'blocks')
                Wrap(spacing: AanganSpace.sm, children: [
                  for (final b in blocks)
                    FilterChip(
                      key: Key('aud-block-${b.name}'),
                      label: Text(b.name),
                      selected: _blocks.contains(b.id),
                      onSelected: (on) => setState(() => on ? _blocks.add(b.id) : _blocks.remove(b.id)),
                    ),
                ]),
              if (_audience == 'roles')
                Wrap(spacing: AanganSpace.sm, children: [
                  for (final (r, label) in [
                    (MemberRole.owner, t.roleOwner),
                    (MemberRole.tenant, t.roleTenant),
                    (MemberRole.guard, t.roleGuard),
                    (MemberRole.committee, t.roleCommittee),
                  ])
                    FilterChip(
                      key: Key('aud-role-${r.name}'),
                      label: Text(label),
                      selected: _roles.contains(r),
                      onSelected: (on) => setState(() => on ? _roles.add(r) : _roles.remove(r)),
                    ),
                ]),
              SwitchListTile(
                key: const Key('notice-pin'),
                contentPadding: EdgeInsets.zero,
                title: Text(t.pinNotice),
                value: _pinned,
                onChanged: (v) => setState(() => _pinned = v),
              ),
            ],
            if (_error != null) Text(_error!, style: const TextStyle(color: AanganColors.danger)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          key: const Key('send-notice'),
          style: widget.emergency ? FilledButton.styleFrom(backgroundColor: AanganColors.danger) : null,
          onPressed: () async {
            if (_title.text.trim().isEmpty) return setState(() => _error = '${t.noticeTitleLabel}: ${t.requiredField}');
            if (widget.emergency) {
              final sure = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  content: Text(t.emergencyConfirm),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
                    FilledButton(
                      key: const Key('confirm-emergency'),
                      style: FilledButton.styleFrom(backgroundColor: AanganColors.danger),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(t.publish),
                    ),
                  ],
                ),
              );
              if (sure != true) return;
            }
            if (!context.mounted) return;
            Navigator.pop(
              context,
              NewNotice(
                title: _title.text.trim(),
                body: _body.text.trim(),
                emergency: widget.emergency,
                pinned: _pinned,
                blocks: _audience == 'blocks' && _blocks.isNotEmpty ? _blocks.toList() : null,
                roles: _audience == 'roles' && _roles.isNotEmpty ? _roles.toList() : null,
              ),
            );
          },
          child: Text(t.publish),
        ),
      ],
    );
  }
}
