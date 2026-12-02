import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final staffProvider = FutureProvider.family<List<Staff>, String>(
  (ref, societyId) => ref.watch(societyRepositoryProvider).staff(societyId),
);

/// Daily help across the society; the committee records police verification
/// after seeing the documents (FR-GATE-04; no Aadhaar numbers are stored).
class StaffPage extends ConsumerWidget {
  const StaffPage({super.key, required this.societyId});
  final String societyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AanganSpace.xl),
      children: [
        Text(t.adminDailyHelp, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AanganSpace.lg),
        switch (ref.watch(staffProvider(societyId))) {
          AsyncData(:final value) when value.isEmpty => Text(t.noStaff, style: const TextStyle(color: AanganColors.ink2)),
          AsyncData(:final value) => Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text(t.colName)),
                    DataColumn(label: Text(t.colService)),
                    DataColumn(label: Text(t.colPhone)),
                    DataColumn(label: Text(t.colVerification)),
                  ],
                  rows: [
                    for (final s in value)
                      DataRow(cells: [
                        DataCell(Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(t.serviceName(s.service))),
                        DataCell(Text(s.phone ?? '')),
                        DataCell(DropdownButton<PoliceVerification>(
                          key: Key('verification-${s.fullName}'),
                          value: s.verification,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final v in PoliceVerification.values)
                              DropdownMenuItem(value: v, child: Text(t.verificationName(v))),
                          ],
                          onChanged: (v) async {
                            if (v == null) return;
                            await ref.read(societyRepositoryProvider).setPoliceVerification(s.id, v);
                            ref.invalidate(staffProvider(societyId));
                          },
                        )),
                      ]),
                  ],
                ),
              ),
            ),
          AsyncError() => Text(t.loadFailed),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}
