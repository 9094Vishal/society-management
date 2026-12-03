import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../models/visit.dart';
import 'billing_repository.dart';
import 'society_repository.dart';

/// Ways to pay. Online: upi, card, netbanking. At the office: cash, cheque, bankTransfer.
enum PayMethod {
  upi,
  card,
  netbanking,
  cash,
  cheque,
  bankTransfer;

  String get dbName => this == bankTransfer ? 'bank_transfer' : name;
  static PayMethod parse(String s) => s == 'bank_transfer' ? bankTransfer : PayMethod.values.byName(s);
  bool get online => this == upi || this == card || this == netbanking;
}

class Payment {
  const Payment({
    required this.id,
    required this.amountPaise,
    required this.method,
    required this.status,
    required this.createdAt,
    this.feePaise = 0,
    this.feePassed = false,
    this.receiptNumber,
    this.receivedAt,
    this.reference,
    this.unitLabel,
    this.failureReason,
  });

  factory Payment.fromJson(Map<String, dynamic> j, {String? unitLabel}) => Payment(
        id: j['id'] as String,
        amountPaise: (j['amount_paise'] as num).toInt(),
        method: PayMethod.parse(j['method'] as String),
        status: j['status'] as String,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        feePaise: (j['fee_paise'] as num?)?.toInt() ?? 0,
        feePassed: j['fee_passed'] as bool? ?? false,
        receiptNumber: j['receipt_number'] as String?,
        receivedAt: j['received_at'] == null ? null : DateTime.parse(j['received_at'] as String).toLocal(),
        reference: j['reference'] as String?,
        unitLabel: unitLabel,
        failureReason: j['failure_reason'] as String?,
      );

  final String id;
  final int amountPaise;
  final PayMethod method;

  /// pending, captured, failed or refunded.
  final String status;
  final DateTime createdAt;
  final int feePaise;
  final bool feePassed;
  final String? receiptNumber;
  final DateTime? receivedAt;
  final String? reference;
  final String? unitLabel;
  final String? failureReason;

  bool get captured => status == 'captured';
}

/// What the society charges on top for each online method (FR-BILL-07).
class FeeSettings {
  const FeeSettings({this.cardBp = 0, this.netbankingBp = 0});
  final int cardBp;
  final int netbankingBp;

  /// UPI is never surcharged.
  int bpFor(PayMethod m) => switch (m) {
        PayMethod.card => cardBp,
        PayMethod.netbanking => netbankingBp,
        _ => 0,
      };

  /// Same rounding as start_online_payment.
  int feeFor(PayMethod m, int amountPaise) => (amountPaise * bpFor(m) / 10000).round();
}

class PaymentStart {
  const PaymentStart({required this.paymentId, required this.totalPaise, required this.feePaise, this.url});
  final String paymentId;
  final int totalPaise;
  final int feePaise;

  /// The aggregator's payment page. Null in demo mode.
  final String? url;
}

/// Payments (FR-BILL-04/06/07). Recording, receipts, ledger posting and
/// allocation happen in the database (20270412000000_payments.sql).
abstract interface class PaymentRepository {
  Future<bool> onlineReady(String societyId);
  Future<FeeSettings> feeSettings(String societyId);
  Future<void> setFeeSettings(String societyId, FeeSettings settings);
  Future<PaymentStart> startPayment(String unitId, {required int amountPaise, required PayMethod method});

  /// Live status of one payment, until it is captured or failed.
  Stream<Payment> watchPayment(String paymentId);
  Future<List<Payment>> unitPayments(String unitId);
  Future<List<Payment>> societyPayments(String societyId);
  Future<Payment> recordOffline(String unitId,
      {required int amountPaise, required PayMethod method, String? reference, required DateTime receivedOn});
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SupabasePaymentRepository implements PaymentRepository {
  SupabasePaymentRepository(this._db);
  final SupabaseClient _db;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw SocietyRepositoryException(e.message);
    } on FunctionException catch (e) {
      final d = e.details;
      throw SocietyRepositoryException(d is Map ? '${d['error']}' : '$d');
    }
  }

  @override
  Future<bool> onlineReady(String societyId) =>
      _guard(() async => await _db.rpc<bool>('online_payment_ready', params: {'p_society': societyId}));

  @override
  Future<FeeSettings> feeSettings(String societyId) => _guard(() async {
        final r = await _db.from('societies').select('card_fee_bp, netbanking_fee_bp').eq('id', societyId).single();
        return FeeSettings(cardBp: r['card_fee_bp'] as int, netbankingBp: r['netbanking_fee_bp'] as int);
      });

  @override
  Future<void> setFeeSettings(String societyId, FeeSettings s) => _guard(() =>
      _db.from('societies').update({'card_fee_bp': s.cardBp, 'netbanking_fee_bp': s.netbankingBp}).eq('id', societyId));

  @override
  Future<PaymentStart> startPayment(String unitId, {required int amountPaise, required PayMethod method}) => _guard(() async {
        final res = await _db.functions
            .invoke('create-payment', body: {'unit_id': unitId, 'amount_paise': amountPaise, 'method': method.dbName});
        final d = res.data as Map<String, dynamic>;
        return PaymentStart(
          paymentId: d['payment_id'] as String,
          url: d['url'] as String,
          totalPaise: (d['total_paise'] as num).toInt(),
          feePaise: (d['fee_paise'] as num).toInt(),
        );
      });

  @override
  Stream<Payment> watchPayment(String paymentId) => _db
      .from('payments')
      .stream(primaryKey: ['id'])
      .eq('id', paymentId)
      .where((rows) => rows.isNotEmpty)
      .map((rows) => Payment.fromJson(rows.first));

  @override
  Future<List<Payment>> unitPayments(String unitId) => _guard(() async => (await _db
          .from('payments')
          .select()
          .eq('unit_id', unitId)
          .eq('status', 'captured')
          .order('received_at', ascending: false)
          .limit(50))
      .map(Payment.fromJson)
      .toList());

  @override
  Future<List<Payment>> societyPayments(String societyId) => _guard(() async {
        final rows = await _db
            .from('payments')
            .select('*, units(number, blocks(name))')
            .eq('society_id', societyId)
            .order('created_at', ascending: false)
            .limit(100);
        return [
          for (final r in rows)
            Payment.fromJson(r,
                unitLabel: (r['units'] as Map?) == null
                    ? null
                    : ((r['units']['blocks'] as Map?)?['name'] == null
                        ? r['units']['number'] as String
                        : '${r['units']['blocks']['name']}-${r['units']['number']}')),
        ];
      });

  @override
  Future<Payment> recordOffline(String unitId,
          {required int amountPaise, required PayMethod method, String? reference, required DateTime receivedOn}) =>
      _guard(() async => Payment.fromJson(await _db.rpc<Map<String, dynamic>>('record_offline_payment', params: {
            'p_unit': unitId,
            'p_amount_paise': amountPaise,
            'p_method': method.dbName,
            'p_reference': reference,
            'p_received_on': _day(receivedOn),
          })));
}

/// In-memory payments for demo mode and tests. A started payment waits until
/// [completeDemo] (the demo stands in for the payment page), then reduces the
/// flat's dues in the demo billing.
class DemoPaymentRepository implements PaymentRepository {
  DemoPaymentRepository({DemoBillingRepository? billing, this.ready = true}) : billing = billing ?? DemoBillingRepository();

  final DemoBillingRepository billing;
  bool ready;
  FeeSettings _fees = const FeeSettings(cardBp: 200);
  final List<(String unitId, Payment payment)> _payments = [];
  final _changes = StreamController<void>.broadcast();
  var _receipt = 0;

  @override
  Future<bool> onlineReady(String societyId) async => ready;

  @override
  Future<FeeSettings> feeSettings(String societyId) async => _fees;

  @override
  Future<void> setFeeSettings(String societyId, FeeSettings settings) async => _fees = settings;

  @override
  Future<PaymentStart> startPayment(String unitId, {required int amountPaise, required PayMethod method}) async {
    if (!ready) throw const SocietyRepositoryException('online payment is not set up for this society yet');
    if (!method.online) throw const SocietyRepositoryException('choose UPI, card or net banking');
    if (amountPaise < 100) throw const SocietyRepositoryException('amount must be between ₹1 and ₹10,00,000');
    final fee = _fees.feeFor(method, amountPaise);
    final p = Payment(
        id: newUuid(),
        amountPaise: amountPaise,
        method: method,
        status: 'pending',
        createdAt: DateTime.now(),
        feePaise: fee,
        feePassed: fee > 0);
    _payments.add((unitId, p));
    return PaymentStart(paymentId: p.id, totalPaise: amountPaise + fee, feePaise: fee);
  }

  Payment _capture(String id, {String? reference, DateTime? receivedOn}) {
    final i = _payments.indexWhere((e) => e.$2.id == id);
    final (unitId, p) = _payments[i];
    final done = Payment(
      id: p.id,
      amountPaise: p.amountPaise,
      method: p.method,
      status: 'captured',
      createdAt: p.createdAt,
      feePaise: p.feePaise,
      feePassed: p.feePassed,
      receiptNumber: 'RCP/2026-27/${(++_receipt).toString().padLeft(4, '0')}',
      receivedAt: receivedOn ?? DateTime.now(),
      reference: reference ?? p.reference,
    );
    _payments[i] = (unitId, done);
    billing.applyDemoPayment(unitId, p.amountPaise);
    _changes.add(null);
    return done;
  }

  /// Demo stand-in for the aggregator confirming the payment.
  void completeDemo(String paymentId) => _capture(paymentId);

  @override
  Stream<Payment> watchPayment(String paymentId) async* {
    Payment current() => _payments.firstWhere((e) => e.$2.id == paymentId).$2;
    yield current();
    await for (final _ in _changes.stream) {
      yield current();
    }
  }

  @override
  Future<List<Payment>> unitPayments(String unitId) async =>
      [for (final e in _payments.reversed) if (e.$1 == unitId && e.$2.captured) e.$2];

  @override
  Future<List<Payment>> societyPayments(String societyId) async => [
        for (final e in _payments.reversed)
          Payment(
            id: e.$2.id,
            amountPaise: e.$2.amountPaise,
            method: e.$2.method,
            status: e.$2.status,
            createdAt: e.$2.createdAt,
            feePaise: e.$2.feePaise,
            receiptNumber: e.$2.receiptNumber,
            receivedAt: e.$2.receivedAt,
            reference: e.$2.reference,
            unitLabel: billing.labelOf(e.$1),
          ),
      ];

  @override
  Future<Payment> recordOffline(String unitId,
      {required int amountPaise, required PayMethod method, String? reference, required DateTime receivedOn}) async {
    if (method.online) throw const SocietyRepositoryException('record cash, cheque or bank transfer here');
    if (amountPaise <= 0) throw const SocietyRepositoryException('amount must be more than 0');
    if (method != PayMethod.cash && (reference ?? '').trim().isEmpty) {
      throw const SocietyRepositoryException('enter the cheque number or transfer reference');
    }
    final p = Payment(
        id: newUuid(), amountPaise: amountPaise, method: method, status: 'pending', createdAt: DateTime.now(), reference: reference);
    _payments.add((unitId, p));
    return _capture(p.id, reference: reference, receivedOn: receivedOn);
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  if (ref.watch(backendEnabledProvider)) return SupabasePaymentRepository(Supabase.instance.client);
  final billing = ref.watch(billingRepositoryProvider);
  return DemoPaymentRepository(billing: billing is DemoBillingRepository ? billing : null);
});

/// Opens the aggregator's payment page. The phone app uses url_launcher;
/// tests use a fake.
abstract interface class PaymentLauncher {
  Future<void> open(String url);
}

final paymentLauncherProvider = Provider<PaymentLauncher>((_) => throw UnimplementedError('override in the app'));
