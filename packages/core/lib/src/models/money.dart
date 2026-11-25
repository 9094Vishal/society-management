import 'package:intl/intl.dart';

/// Amounts are stored as whole paise (integers) everywhere: in Dart and in
/// Postgres (bigint). Never use double for money.
String formatInr(int paise, {bool showPaise = false}) {
  final format = NumberFormat.currency(
    locale: 'en_IN', // lakh/crore grouping: 1,25,000 (NFR-20)
    symbol: '₹',
    decimalDigits: showPaise ? 2 : 0,
  );
  return format.format(paise / 100);
}
