import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../files.dart';
import 'import_preview_screen.dart';

final rosterProvider = FutureProvider.family<List<RosterEntry>, String>(
  (ref, societyId) => ref.watch(societyRepositoryProvider).roster(societyId),
);

final requiresApprovalProvider = FutureProvider.family<bool, String>(
  (ref, societyId) => ref.watch(societyRepositoryProvider).requiresApproval(societyId),
);

final approvalsProvider = FutureProvider.family<List<ApprovalRequest>, String>(
  (ref, societyId) => ref.watch(societyRepositoryProvider).awaitingApproval(societyId),
);

/// Flats and their people, with Excel import (FR-SET-02/03).
class MembersPage extends ConsumerWidget {
  const MembersPage({super.key, required this.societyId});
  final String societyId;

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final bytes = await ref.read(fileServiceProvider).pickExcel();
    if (bytes == null || !context.mounted) return;

    final summary = await Navigator.of(context).push<ImportSummary>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => ImportPreviewScreen(societyId: societyId, preview: UnitImport.parse(bytes)),
    ));
    if (summary == null) return;
    ref.invalidate(rosterProvider(societyId));
    messenger..hideCurrentSnackBar()..showSnackBar(SnackBar(
      content: Text(t.importDone(summary.unitsCreated, summary.unitsUpdated, summary.invites)),
    ));
  }

  Future<void> _sendInvites(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await ref.read(societyRepositoryProvider).sendInvites(societyId);
      messenger..hideCurrentSnackBar()..showSnackBar(SnackBar(
        content: Text([t.invitesSent(r.sent), if (r.failed > 0) t.invitesFailed(r.failed)].join(' ')),
      ));
    } on SocietyRepositoryException catch (e) {
      messenger..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    }
    ref.invalidate(rosterProvider(societyId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final roster = ref.watch(rosterProvider(societyId));
    final unsent = roster.value?.fold<int>(0, (sum, e) => sum + e.unsentInvites) ?? 0;

    final actions = Wrap(
      spacing: AanganSpace.md,
      runSpacing: AanganSpace.sm,
      children: [
        OutlinedButton.icon(
          key: const Key('download-template'),
          onPressed: () => ref.read(fileServiceProvider).save('aangan-flats-template.xlsx', UnitImport.buildTemplate()),
          icon: const Icon(Icons.download_outlined),
          label: Text(t.downloadTemplate),
        ),
        FilledButton.icon(
          key: const Key('import-excel'),
          onPressed: () => _import(context, ref),
          icon: const Icon(Icons.upload_file_outlined),
          label: Text(t.importExcel),
        ),
        if (unsent > 0)
          FilledButton.icon(
            key: const Key('send-invites'),
            onPressed: () => _sendInvites(context, ref),
            icon: const Icon(Icons.sms_outlined),
            label: Text(t.sendInvites(unsent)),
          ),
      ],
    );

    return ListView(
      padding: const EdgeInsets.all(AanganSpace.xl),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AanganSpace.lg,
          runSpacing: AanganSpace.md,
          children: [
            Text(t.adminMembers, style: Theme.of(context).textTheme.headlineSmall),
            actions,
          ],
        ),
        const SizedBox(height: AanganSpace.md),
        _ApprovalSettings(societyId: societyId),
        _Approvals(societyId: societyId),
        const SizedBox(height: AanganSpace.lg),
        switch (roster) {
          AsyncData(:final value) when value.isEmpty => Card(
              child: Padding(
                padding: const EdgeInsets.all(AanganSpace.xl),
                child: Text(t.membersEmpty, style: const TextStyle(color: AanganColors.ink2)),
              ),
            ),
          AsyncData(:final value) => _RosterTable(entries: value),
          AsyncError() => Column(children: [
              Text(t.loadFailed),
              TextButton(onPressed: () => ref.invalidate(rosterProvider(societyId)), child: Text(t.retry)),
            ]),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

class _RosterTable extends StatelessWidget {
  const _RosterTable({required this.entries});
  final List<RosterEntry> entries;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.flatCount(entries.length), style: const TextStyle(color: AanganColors.ink2)),
        const SizedBox(height: AanganSpace.sm),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                DataColumn(label: Text(t.colFlat)),
                DataColumn(label: Text(t.colFloor), numeric: true),
                DataColumn(label: Text(t.colArea), numeric: true),
                DataColumn(label: Text(t.colType)),
                DataColumn(label: Text(t.colOwners)),
                DataColumn(label: Text(t.colTenants)),
                DataColumn(label: Text(t.colStatus)),
              ],
              rows: [
                for (final e in entries)
                  DataRow(cells: [
                    DataCell(Text(e.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(e.floor?.toString() ?? '')),
                    DataCell(Text(e.carpetAreaSqft?.toStringAsFixed(0) ?? '')),
                    DataCell(Text(e.unitType ?? '')),
                    DataCell(Text(e.owners ?? '')),
                    DataCell(Text(e.tenants ?? '')),
                    DataCell(_StatusChip(entry: e)),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Joined, invited, or not yet sent (FR-SET-04: activation tracked per flat).
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.entry});
  final RosterEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (label, color) = entry.activeMembers > 0
        ? (t.statusJoined(entry.activeMembers), AanganColors.success)
        : entry.unsentInvites > 0
            ? (t.statusNotSent, AanganColors.warning)
            : entry.pendingInvites > 0
                ? (t.statusSent, AanganColors.ink2)
                : ('', AanganColors.ink3);
    return Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600));
  }
}

class _ApprovalSettings extends ConsumerWidget {
  const _ApprovalSettings({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final value = ref.watch(requiresApprovalProvider(societyId)).value;
    return SwitchListTile(
      key: const Key('require-approval'),
      contentPadding: EdgeInsets.zero,
      title: Text(t.requireApproval),
      subtitle: Text(t.requireApprovalHelp),
      value: value ?? false,
      onChanged: value == null
          ? null
          : (v) async {
              await ref.read(societyRepositoryProvider).setRequiresApproval(societyId, v);
              ref.invalidate(requiresApprovalProvider(societyId));
            },
    );
  }
}

class _Approvals extends ConsumerWidget {
  const _Approvals({required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final requests = ref.watch(approvalsProvider(societyId)).value ?? const [];
    if (requests.isEmpty) return const SizedBox.shrink();

    Future<void> review(ApprovalRequest r, bool approve) async {
      await ref.read(societyRepositoryProvider).reviewInvite(r.id, approve: approve);
      ref.invalidate(approvalsProvider(societyId));
      ref.invalidate(rosterProvider(societyId));
    }

    return Card(
      key: const Key('approvals'),
      color: AanganColors.warningSurface,
      child: Padding(
        padding: const EdgeInsets.all(AanganSpace.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.approvalsTitle(requests.length),
              style: const TextStyle(color: AanganColors.warning, fontWeight: FontWeight.w700)),
          for (final r in requests)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${r.fullName ?? r.phone} · ${t.roleName(r.role)} · ${r.unitLabel}'),
              subtitle: Text([r.phone, if (r.invitedByName != null) t.approvalAddedBy(r.invitedByName!)].join(' · ')),
              trailing: Wrap(spacing: AanganSpace.sm, children: [
                OutlinedButton(onPressed: () => review(r, false), child: Text(t.decline)),
                FilledButton(onPressed: () => review(r, true), child: Text(t.approve)),
              ]),
            ),
        ]),
      ),
    );
  }
}
