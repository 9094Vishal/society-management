import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../gate/visit_widgets.dart';

final noticesProvider = StreamProvider.autoDispose.family<List<Notice>, String>(
    (ref, societyId) => ref.watch(communityRepositoryProvider).watchNotices(societyId));
final _readProvider = FutureProvider.autoDispose<Set<String>>((ref) => ref.watch(communityRepositoryProvider).readNoticeIds());

/// Emergency broadcasts from the last day, in red at the top (FR-COM-04).
class EmergencyBanner extends ConsumerWidget {
  const EmergencyBanner({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final active = (ref.watch(noticesProvider(societyId)).value ?? const <Notice>[]).where((n) => n.activeEmergency);
    return Column(children: [
      for (final n in active)
        Container(
          key: Key('emergency-${n.id}'),
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(AanganSpace.lg, AanganSpace.sm, AanganSpace.lg, 0),
          padding: const EdgeInsets.all(AanganSpace.md),
          decoration: BoxDecoration(color: AanganColors.danger, borderRadius: BorderRadius.circular(AanganRadius.md)),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${t.emergencyLabel}: ${n.title}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              Text(n.body),
            ]),
          ),
        ),
    ]);
  }
}

/// Pinned notices on Home (FR-COM-01).
class PinnedNotices extends ConsumerWidget {
  const PinnedNotices({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = (ref.watch(noticesProvider(societyId)).value ?? const <Notice>[])
        .where((n) => n.pinned && !n.activeEmergency)
        .take(3);
    return Column(children: [
      for (final n in pinned)
        Card(
          child: ListTile(
            leading: const Icon(Icons.push_pin_outlined, color: AanganColors.brand),
            title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(n.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => showNotice(context, ref, n),
          ),
        ),
    ]);
  }
}

Future<void> showNotice(BuildContext context, WidgetRef ref, Notice n) async {
  ref.read(communityRepositoryProvider).markRead(n.id).then((_) => ref.invalidate(_readProvider), onError: (_) {});
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(AanganSpace.xl, 0, AanganSpace.xl, AanganSpace.xl),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(n.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(visitTime(context, n.publishedAt), style: const TextStyle(color: AanganColors.ink3)),
        const SizedBox(height: AanganSpace.md),
        Text(n.body, style: const TextStyle(fontSize: 16)),
      ]),
    ),
  );
}

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final read = ref.watch(_readProvider).value ?? const <String>{};
    final date = MaterialLocalizations.of(context).formatShortDate;
    return Scaffold(
      appBar: AppBar(title: Text(t.noticesTitle)),
      body: switch (ref.watch(noticesProvider(societyId))) {
        AsyncData(:final value) when value.isEmpty => Center(child: Text(t.noNotices)),
        AsyncData(:final value) => ListView(children: [
            for (final n in value)
              ListTile(
                key: Key('notice-${n.title}'),
                leading: Icon(
                  n.emergency ? Icons.campaign : (n.pinned ? Icons.push_pin : Icons.article_outlined),
                  color: n.emergency ? AanganColors.danger : AanganColors.brand,
                ),
                title: Text(n.title,
                    style: TextStyle(fontWeight: read.contains(n.id) ? FontWeight.normal : FontWeight.w700)),
                subtitle: Text(n.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Text(date(n.publishedAt)),
                onTap: () => showNotice(context, ref, n),
              ),
          ]),
        AsyncError() => Center(child: Text(t.loadFailed)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
