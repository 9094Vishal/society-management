import 'package:aangan_core/aangan_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats paise as rupees with Indian digit grouping', () {
    expect(formatInr(345000), '₹3,450');
    expect(formatInr(1250000000), '₹1,25,00,000');
    expect(formatInr(123456, showPaise: true), '₹1,234.56');
  });

  test('role helpers', () {
    expect(MemberRole.tenant.isResident, isTrue);
    expect(MemberRole.guard.isResident, isFalse);
    expect(MemberRole.committee.canManageSociety, isTrue);
    expect(MemberRole.parse('manager'), MemberRole.manager);
  });
}
