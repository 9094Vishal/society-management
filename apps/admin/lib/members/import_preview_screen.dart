import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows what an Excel file will do before anything is saved. Errors must be
/// fixed in the sheet; warnings can be imported as they are.
/// Pops with an [ImportSummary] once the import succeeds.
class ImportPreviewScreen extends ConsumerStatefulWidget {
  const ImportPreviewScreen({super.key, required this.societyId, required this.preview});
  final String societyId;
  final UnitImportPreview preview;

  @override
  ConsumerState<ImportPreviewScreen> createState() => _ImportPreviewScreenState();
}

class _ImportPreviewScreenState extends ConsumerState<ImportPreviewScreen> {
  static const _previewRows = 50;
  bool _busy = false;
  String? _error;

  Future<void> _import() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final summary = await ref.read(societyRepositoryProvider).importUnits(widget.societyId, widget.preview.rows);
      if (mounted) Navigator.of(context).pop(summary);
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = widget.preview;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(t.importPreviewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AanganSpace.xl),
        children: [
          if (p.rows.isNotEmpty)
            Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
              Chip(label: Text(t.flatCount(p.rows.length))),
              Chip(label: Text(t.importOwners(p.ownerCount))),
              Chip(label: Text(t.importTenants(p.tenantCount))),
              if (p.totalDuesPaise > 0) Chip(label: Text(t.importDues(formatInr(p.totalDuesPaise)))),
            ]),
          if (p.errors.isNotEmpty) ...[
            const SizedBox(height: AanganSpace.lg),
            _IssueBox(
              key: const Key('import-errors'),
              title: t.importErrorsTitle(p.errors.length),
              help: t.importErrorsHelp,
              issues: p.errors,
              color: AanganColors.danger,
              background: const Color(0xFFFBEBEB),
            ),
          ],
          if (p.warnings.isNotEmpty) ...[
            const SizedBox(height: AanganSpace.lg),
            _IssueBox(
              key: const Key('import-warnings'),
              title: t.importWarningsTitle(p.warnings.length),
              issues: p.warnings,
              color: AanganColors.warning,
              background: AanganColors.warningSurface,
            ),
          ],
          if (p.rows.isNotEmpty) ...[
            const SizedBox(height: AanganSpace.xl),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(t.colFlat)),
                    DataColumn(label: Text(t.colArea), numeric: true),
                    DataColumn(label: Text(t.fieldOwnerName)),
                    DataColumn(label: Text(t.fieldOwnerPhone)),
                    DataColumn(label: Text(t.fieldTenantName)),
                    DataColumn(label: Text(t.fieldTenantPhone)),
                    DataColumn(label: Text(t.fieldBalance), numeric: true),
                  ],
                  rows: [
                    for (final r in p.rows.take(_previewRows))
                      DataRow(cells: [
                        DataCell(Text(r.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(r.carpetAreaSqft?.toStringAsFixed(0) ?? '')),
                        DataCell(Text(r.ownerName ?? '')),
                        DataCell(Text(r.ownerPhone ?? '')),
                        DataCell(Text(r.tenantName ?? '')),
                        DataCell(Text(r.tenantPhone ?? '')),
                        DataCell(Text(r.openingBalancePaise == 0 ? '' : formatInr(r.openingBalancePaise, showPaise: true))),
                      ]),
                  ],
                ),
              ),
            ),
            if (p.rows.length > _previewRows)
              Padding(
                padding: const EdgeInsets.only(top: AanganSpace.sm),
                child: Text('+ ${p.rows.length - _previewRows}', style: text.bodySmall),
              ),
          ],
          if (_error != null) ...[
            const SizedBox(height: AanganSpace.lg),
            Text(t.importFailed(_error!), style: const TextStyle(color: AanganColors.danger)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AanganSpace.lg),
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
            const SizedBox(width: AanganSpace.md),
            FilledButton(
              key: const Key('confirm-import'),
              onPressed: p.canImport && !_busy ? _import : null,
              child: Text(t.importConfirm(p.rows.length)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _IssueBox extends StatelessWidget {
  const _IssueBox({
    super.key,
    required this.title,
    required this.issues,
    required this.color,
    required this.background,
    this.help,
  });

  final String title;
  final String? help;
  final List<ImportIssue> issues;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AanganSpace.lg),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AanganRadius.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          if (help != null) Text(help!, style: TextStyle(color: color)),
          const SizedBox(height: AanganSpace.sm),
          for (final issue in issues.take(100))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text.rich(TextSpan(children: [
                if (issue.sheetRow > 0)
                  TextSpan(
                    text: '${t.issueRow(issue.sheetRow)} · ${t.importFieldName(issue.field)}: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                TextSpan(text: t.importIssueMessage(issue)),
              ])),
            ),
          if (issues.length > 100) Text('+ ${issues.length - 100}'),
        ],
      ),
    );
  }
}
