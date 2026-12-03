import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fees: UPI never charged; cards as the society chose, rounded like the database', () {
    const fees = FeeSettings(cardBp: 200, netbankingBp: 150);
    expect(fees.feeFor(PayMethod.upi, 345000), 0);
    expect(fees.feeFor(PayMethod.card, 345000), 6900);
    expect(fees.feeFor(PayMethod.netbanking, 333), 5); // 4.995 -> 5
  });

  test('a payment settles the oldest bill first and the rest is an advance', () async {
    final billing = DemoBillingRepository(units: () => const [DemoBillingUnit(id: 'u', label: 'A-1', areaSqft: 100)]);
    await billing.saveHead('s', const BillingHead(id: '', name: 'Maint', method: BillingMethod.fixed, accountId: 'acc-4100', ratePaise: 100000));
    for (final month in [1, 2]) {
      final run = await billing.createRun('s', periodStart: DateTime(2027, month), months: 1, dueDate: DateTime(2027, month, 15));
      await billing.issueRun(run.id);
    }
    final payments = DemoPaymentRepository(billing: billing);
    final p = await payments.recordOffline('u', amountPaise: 150000, method: PayMethod.cash, receivedOn: DateTime.now());
    expect(p.receiptNumber, 'RCP/2026-27/0001');
    final invs = await billing.invoices('u'); // newest first
    expect(invs.map((i) => i.status), ['partially_paid', 'paid']);
    expect(await billing.unitBalance('u'), 50000);

    await expectLater(payments.recordOffline('u', amountPaise: 100, method: PayMethod.cheque, receivedOn: DateTime.now()),
        throwsA(isA<SocietyRepositoryException>()));
    await expectLater(payments.recordOffline('u', amountPaise: 100, method: PayMethod.upi, receivedOn: DateTime.now()),
        throwsA(isA<SocietyRepositoryException>()));
  });
}
