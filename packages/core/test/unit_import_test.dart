import 'package:aangan_core/aangan_core.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a one-sheet workbook from rows of cell values.
List<int> workbook(List<List<CellValue?>> rows, {String sheet = 'Sheet1'}) {
  final book = Excel.createExcel();
  final defaultName = book.getDefaultSheet()!;
  if (defaultName != sheet) book.rename(defaultName, sheet);
  for (final row in rows) {
    book.appendRow(sheet, row);
  }
  return book.encode()!;
}

CellValue t(String s) => TextCellValue(s);

final templateHeader = [for (final h in UnitImport.headers.values) t(h)];

void main() {
  group('normalizeIndianMobile', () {
    test('accepts common ways of writing a number', () {
      for (final raw in ['9876543210', '98765 43210', '+91 98765-43210', '919876543210', '09876543210', '(98765) 43210']) {
        expect(normalizeIndianMobile(raw), '+919876543210', reason: raw);
      }
    });
    test('rejects landlines, short numbers and non-Indian numbers', () {
      for (final raw in ['02024567890', '12345', '5876543210', '+14155550100', 'abc']) {
        expect(normalizeIndianMobile(raw), isNull, reason: raw);
      }
    });
  });

  group('rupeesToPaise', () {
    test('parses amounts exactly', () {
      expect(rupeesToPaise('5000'), 500000);
      expect(rupeesToPaise('₹1,23,456.5'), 12345650);
      expect(rupeesToPaise('Rs. 1,200.75'), 120075);
      expect(rupeesToPaise('-1200'), -120000);
      expect(rupeesToPaise('(1,200)'), -120000);
      expect(rupeesToPaise('0.1'), 10);
    });
    test('rejects things that are not amounts', () {
      for (final raw in ['', 'abc', '12.345', '1-2', '₹']) {
        expect(rupeesToPaise(raw), isNull, reason: raw);
      }
    });
  });

  test('the template reads back as an empty sheet with all headings recognised', () {
    final preview = UnitImport.parse(UnitImport.buildTemplate());
    expect(preview.rows, isEmpty);
    expect(preview.issues.single.code, ImportIssueCode.empty);
  });

  test('reads a filled template, including numbers Excel stored as numbers', () {
    final bytes = workbook([
      templateHeader,
      [t('A'), t('101'), IntCellValue(1), IntCellValue(850), t('2BHK'), t('Meera Joshi'), DoubleCellValue(9800000001), t('Arjun Rao'), t('+91 98000 00002'), IntCellValue(5000)],
      [t('A'), IntCellValue(102), t('G'), DoubleCellValue(900.5), null, t('Kiran Shah'), t('098000 00003'), null, null, t('-1,200.50')],
      [], // blank rows are skipped
      [null, t('Shop 1'), null, null, t('Shop')],
    ], sheet: UnitImport.dataSheet);

    final preview = UnitImport.parse(bytes);
    expect(preview.issues, isEmpty);
    expect(preview.canImport, isTrue);
    expect(preview.rows.map((r) => r.label), ['A-101', 'A-102', 'Shop 1']);
    expect(preview.ownerCount, 2);
    expect(preview.tenantCount, 1);
    expect(preview.totalDuesPaise, 500000);

    final a101 = preview.rows[0];
    expect(a101.ownerPhone, '+919800000001');
    expect(a101.tenantPhone, '+919800000002');
    expect(a101.carpetAreaSqft, 850);
    expect(a101.toJson()['opening_balance_paise'], 500000);

    final a102 = preview.rows[1];
    expect(a102.number, '102');
    expect(a102.floor, 0);
    expect(a102.carpetAreaSqft, 900.5);
    expect(a102.ownerPhone, '+919800000003');
    expect(a102.openingBalancePaise, -120050);
  });

  test('accepts a society\'s own sheet with different headings and column order', () {
    final bytes = workbook([
      [t('Member list, Green Meadows CHS')], // title row above the headings
      [t('Flat No.'), t('Wing'), t('Member Name'), t('Mobile No'), t('Outstanding')],
      [t('101'), t('B'), t('Asha Patil'), t('9822012345'), t('2,500')],
    ]);
    final preview = UnitImport.parse(bytes);
    expect(preview.issues, isEmpty);
    final row = preview.rows.single;
    expect(row.label, 'B-101');
    expect(row.ownerName, 'Asha Patil');
    expect(row.ownerPhone, '+919822012345');
    expect(row.openingBalancePaise, 250000);
  });

  test('reports every problem with its row number and blocks the import', () {
    final bytes = workbook([
      templateHeader,
      [t('A'), t('101'), t('first'), t('-5'), null, t('Meera'), t('12345')],
      [t('a'), t('101')], // same flat as row 2 (block names ignore case)
      [t('A'), null, null, null, null, t('Kiran'), t('9800000003')],
      [t('A'), t('103'), null, null, null, t('Ravi'), t('9800000004'), t('Ravi'), t('9800000004'), t('lots')],
      [t('A'), t('104'), null, null, null, t('Sunita')], // name without mobile: warning only
    ]);
    final preview = UnitImport.parse(bytes);
    expect(preview.canImport, isFalse);

    final found = {for (final i in preview.issues) '${i.sheetRow}:${i.field.name}:${i.code.name}'};
    expect(found, {
      '2:floor:invalidNumber',
      '2:carpetArea:invalidNumber',
      '2:ownerPhone:invalidPhone',
      '3:number:duplicateFlat',
      '4:number:missingNumber',
      '5:tenantPhone:samePhoneTwice',
      '5:openingBalance:invalidAmount',
      '6:ownerName:nameWithoutPhone',
    });
    expect(preview.issues.firstWhere((i) => i.code == ImportIssueCode.duplicateFlat).other, 2);
    expect(preview.warnings.single.sheetRow, 6);
  });

  test('a file that is not a workbook, or has no flat column, is rejected clearly', () {
    expect(UnitImport.parse([1, 2, 3, 4]).issues.single.code, ImportIssueCode.notExcel);
    final noHeader = workbook([
      [t('Name'), t('Phone')],
      [t('Meera'), t('9800000001')],
    ]);
    expect(UnitImport.parse(noHeader).issues.single.code, ImportIssueCode.noHeader);
  });
}
