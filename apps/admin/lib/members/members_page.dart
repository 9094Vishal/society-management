import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../files.dart';
import 'import_preview_screen.dart';

final rosterProvider = FutureProvider.family<List<RosterEntry>, String>(
  (ref, societyId) => ref.watch(societyRepositoryProvider).roster(societyId),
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
    messenger.showSnackBar(SnackBar(
      content: Text(t.importDone(summary.unitsCreated, summary.unitsUpdated, summary.invites)),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final roster = ref.watch(rosterProvider(societyId));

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
                DataColumn(label: Text(t.colInvites), numeric: true),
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
                    DataCell(Text(e.pendingInvites == 0 ? '' : '${e.pendingInvites}')),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
