import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Same flats and heads as the database test (supabase/tests, sprint 6), so
  // the demo arithmetic is checked against the same expected figures.
  DemoBillingRepository repo({String state = 'GJ'}) => DemoBillingRepository(
        stateCode: state,
        units: () => const [
          DemoBillingUnit(id: 'a101', label: 'A-101', areaSqft: 875, tenanted: true),
          DemoBillingUnit(id: 'a102', label: 'A-102', areaSqft: 900),
          DemoBillingUnit(id: 'shop', label: 'Shop 1'),
        ],
      );

  Future<DemoBillingRepository> withHeads() async {
    final r = repo();
    await r.saveHead('s', const BillingHead(id: '', name: 'Maintenance', method: BillingMethod.perSqft, accountId: 'acc-4100', ratePaise: 300));
    await r.saveHead('s', const BillingHead(id: '', name: 'Sinking fund', method: BillingMethod.fixed, accountId: 'acc-3100', ratePaise: 50000));
    await r.saveHead('s',
        const BillingHead(id: '', name: 'Non-occupancy', method: BillingMethod.nonOccupancy, accountId: 'acc-4100', rateBp: 1000));
    return r;
  }

  test('rounding matches the database: monthly x months, to the rupee', () {
    expect(roundToRupee(31250, 3), 93800); // 937.50 -> 938
    expect(roundToRupee(262500, 3), 787500);
    expect(roundToRupee(1, 1), 0);
  });

  test('preview follows the same rules as compute_bills', () async {
    final r = await withHeads();
    final lines = await r.preview('s', 3, DateTime(2027, 4));
    Map<String, int?> flat(String label) =>
        {for (final l in lines.where((l) => l.unitLabel == label)) l.headName: l.amountPaise};
    expect(flat('A-101'), {'Maintenance': 787500, 'Sinking fund': 150000, 'Non-occupancy': 93800});
    expect(flat('A-102'), {'Maintenance': 810000, 'Sinking fund': 150000});
    expect(flat('Shop 1'), {'Maintenance': null, 'Sinking fund': 150000});
  });

  test('draft, issue, balances; overlapping periods refused; Maharashtra cap', () async {
    final r = await withHeads();
    final run = await r.createRun('s', periodStart: DateTime(2027, 4), months: 3, dueDate: DateTime(2027, 4, 15));
    expect(run.invoiceCount, 3);
    expect(run.totalPaise, 787500 + 150000 + 93800 + 810000 + 150000 + 150000);
    expect(await r.unitBalance('a101'), 0); // drafts are not owed
    await expectLater(r.createRun('s', periodStart: DateTime(2027, 5), months: 1, dueDate: DateTime(2027, 5, 15)),
        throwsA(isA<SocietyRepositoryException>()));
    await r.issueRun(run.id);
    expect(await r.unitBalance('a101'), 1031300);
    expect((await r.invoices('a101')).single.number, 'INV/2026-27/0001');
    await expectLater(r.cancelRun(run.id), throwsA(isA<SocietyRepositoryException>()));

    final mh = repo(state: 'MH');
    await expectLater(
        mh.saveHead('s',
            const BillingHead(id: '', name: 'NOC', method: BillingMethod.nonOccupancy, accountId: 'acc-4100', rateBp: 1500)),
        throwsA(isA<SocietyRepositoryException>()));
  });
}
