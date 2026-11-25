import 'package:excel/excel.dart';

/// Reads the flats-and-members Excel template (FR-SET-03), checks every row,
/// and produces rows ready for the `import_units` database function.
///
/// Problems are reported as codes, not sentences, so the screen can show
/// them in the admin's language.

enum ImportField {
  file,
  block,
  number,
  floor,
  carpetArea,
  unitType,
  ownerName,
  ownerPhone,
  tenantName,
  tenantPhone,
  openingBalance,
}

enum ImportIssueCode {
  /// The file is not a readable .xlsx workbook.
  notExcel,

  /// No sheet has a "Flat number" column.
  noHeader,

  /// The sheet has a header but no flats under it.
  empty,

  /// More than [UnitImport.maxRows] flats.
  tooManyRows,
  missingNumber,

  /// Same block and flat number as an earlier row; `other` = that row.
  duplicateFlat,
  invalidPhone,
  invalidNumber,
  invalidAmount,

  /// Owner and tenant of the same flat have the same mobile.
  samePhoneTwice,

  /// Warning: a name with no mobile. The flat imports; that person is not invited.
  nameWithoutPhone,
}

enum ImportSeverity { error, warning }

class ImportIssue {
  const ImportIssue(this.sheetRow, this.field, this.code,
      {this.value, this.other, this.severity = ImportSeverity.error});

  /// Row number as Excel shows it (header is row 1). 0 = the whole file.
  final int sheetRow;
  final ImportField field;
  final ImportIssueCode code;

  /// The offending cell text, if any.
  final String? value;

  /// For [ImportIssueCode.duplicateFlat]: the earlier row.
  final int? other;
  final ImportSeverity severity;

  bool get isError => severity == ImportSeverity.error;

  @override
  String toString() => 'row $sheetRow ${field.name}: ${code.name}${value == null ? '' : ' ($value)'}';
}

class UnitImportRow {
  const UnitImportRow({
    required this.sheetRow,
    required this.number,
    this.block,
    this.floor,
    this.carpetAreaSqft,
    this.unitType,
    this.ownerName,
    this.ownerPhone,
    this.tenantName,
    this.tenantPhone,
    this.openingBalancePaise = 0,
  });

  final int sheetRow;
  final String? block;
  final String number;
  final int? floor;
  final double? carpetAreaSqft;
  final String? unitType;
  final String? ownerName;

  /// E.164, for example +919876543210.
  final String? ownerPhone;
  final String? tenantName;
  final String? tenantPhone;

  /// Positive: the flat owes the society. Negative: paid in advance.
  final int openingBalancePaise;

  String get label => block == null ? number : '$block-$number';

  /// The shape `import_units` expects.
  Map<String, Object?> toJson() => {
        'block': block,
        'number': number,
        'floor': floor,
        'carpet_area_sqft': carpetAreaSqft,
        'unit_type': unitType,
        'owner_name': ownerName,
        'owner_phone': ownerPhone,
        'tenant_name': tenantName,
        'tenant_phone': tenantPhone,
        'opening_balance_paise': openingBalancePaise,
      };
}

class UnitImportPreview {
  const UnitImportPreview(this.rows, this.issues);

  final List<UnitImportRow> rows;
  final List<ImportIssue> issues;

  List<ImportIssue> get errors => issues.where((i) => i.isError).toList();
  List<ImportIssue> get warnings => issues.where((i) => !i.isError).toList();
  bool get canImport => rows.isNotEmpty && errors.isEmpty;

  int get ownerCount => rows.where((r) => r.ownerPhone != null).length;
  int get tenantCount => rows.where((r) => r.tenantPhone != null).length;
  int get totalDuesPaise =>
      rows.fold(0, (sum, r) => sum + (r.openingBalancePaise > 0 ? r.openingBalancePaise : 0));
}

abstract final class UnitImport {
  static const maxRows = 5000;
  static const dataSheet = 'Flats';
  static const instructionsSheet = 'Instructions';

  /// Column headings, in template order.
  static const headers = {
    ImportField.block: 'Block / Wing',
    ImportField.number: 'Flat number',
    ImportField.floor: 'Floor',
    ImportField.carpetArea: 'Carpet area (sq ft)',
    ImportField.unitType: 'Flat type',
    ImportField.ownerName: 'Owner name',
    ImportField.ownerPhone: 'Owner mobile',
    ImportField.tenantName: 'Tenant name',
    ImportField.tenantPhone: 'Tenant mobile',
    ImportField.openingBalance: 'Opening balance (₹)',
  };

  /// Heading spellings we accept, after lower-casing and removing everything
  /// but letters and digits. Lets societies reuse their own sheets.
  static const _aliases = {
    ImportField.block: ['blockwing', 'block', 'wing', 'tower', 'building'],
    ImportField.number: ['flatnumber', 'flatno', 'flat', 'unitnumber', 'unitno', 'unit', 'shopno'],
    ImportField.floor: ['floor', 'floorno'],
    ImportField.carpetArea: ['carpetareasqft', 'carpetarea', 'areasqft', 'area'],
    ImportField.unitType: ['flattype', 'unittype', 'type', 'bhk'],
    ImportField.ownerName: ['ownername', 'owner', 'membername'],
    ImportField.ownerPhone: ['ownermobile', 'ownerphone', 'ownermobileno', 'ownercontact', 'mobile', 'mobileno', 'phone'],
    ImportField.tenantName: ['tenantname', 'tenant'],
    ImportField.tenantPhone: ['tenantmobile', 'tenantphone', 'tenantmobileno', 'tenantcontact'],
    ImportField.openingBalance: ['openingbalance', 'openingbalancers', 'openingbalanceinr', 'balance', 'dues', 'outstanding', 'arrears'],
  };

  /// A blank template with a Flats sheet (headings only, so example rows
  /// never get imported by mistake) and an Instructions sheet.
  static List<int> buildTemplate() {
    final book = Excel.createExcel();
    final defaultName = book.getDefaultSheet() ?? 'Sheet1';
    book.rename(defaultName, dataSheet);
    book.setDefaultSheet(dataSheet);
    book.appendRow(dataSheet, [for (final h in headers.values) TextCellValue(h)]);

    final help = <List<String>>[
      ['How to fill the Flats sheet'],
      ['One row per flat or shop. Only "Flat number" is required.'],
      ['Mobile numbers: 10 digits. +91 or a leading 0 is fine. Each person gets an invite to join.'],
      ['Opening balance: what the flat owes today. Use a minus sign for an advance, for example -1200.'],
      ['Leave a cell blank if you do not know it. You can import the sheet again later to fill gaps.'],
      [],
      ['Example rows (type yours in the Flats sheet, not here):'],
      headers.values.toList(),
      ['A', '101', '1', '850', '2BHK', 'Meera Joshi', '98000 00001', 'Arjun Rao', '9800000002', '5000'],
      ['A', '102', '1', '900', '2BHK', 'Kiran Shah', '+91 98000 00003', '', '', '-1200'],
      ['', 'Shop 1', '0', '300', 'Shop', '', '', '', '', ''],
    ];
    for (final line in help) {
      book.appendRow(instructionsSheet, [for (final cell in line) TextCellValue(cell)]);
    }
    return book.encode()!;
  }

  static UnitImportPreview parse(List<int> bytes) {
    final Excel book;
    try {
      book = Excel.decodeBytes(bytes);
    } catch (_) {
      return const UnitImportPreview([], [ImportIssue(0, ImportField.file, ImportIssueCode.notExcel)]);
    }

    // Prefer the template's sheet; otherwise the first sheet with a flat-number heading.
    final names = [
      if (book.tables.containsKey(dataSheet)) dataSheet,
      ...book.tables.keys.where((n) => n != dataSheet && n != instructionsSheet),
    ];
    for (final name in names) {
      final sheet = book.tables[name]!;
      for (var i = 0; i < sheet.rows.length && i < 10; i++) {
        final columns = _matchHeader(sheet.rows[i]);
        if (columns.containsKey(ImportField.number)) {
          return _readRows(sheet.rows, i, columns);
        }
      }
    }
    return const UnitImportPreview([], [ImportIssue(0, ImportField.file, ImportIssueCode.noHeader)]);
  }

  static Map<ImportField, int> _matchHeader(List<Data?> row) {
    final found = <ImportField, int>{};
    for (var c = 0; c < row.length; c++) {
      final key = _cellText(row[c])?.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      if (key == null || key.isEmpty) continue;
      for (final entry in _aliases.entries) {
        if (!found.containsKey(entry.key) && entry.value.contains(key)) {
          found[entry.key] = c;
          break;
        }
      }
    }
    return found;
  }

  static UnitImportPreview _readRows(List<List<Data?>> table, int headerIndex, Map<ImportField, int> columns) {
    final rows = <UnitImportRow>[];
    final issues = <ImportIssue>[];
    final seen = <String, int>{};

    for (var i = headerIndex + 1; i < table.length; i++) {
      final sheetRow = i + 1;
      String? text(ImportField f) {
        final c = columns[f];
        if (c == null || c >= table[i].length) return null;
        return _cellText(table[i][c]);
      }

      final values = {for (final f in columns.keys) f: text(f)};
      if (values.values.every((v) => v == null)) continue; // blank row

      if (rows.length + 1 > maxRows) {
        issues.add(const ImportIssue(0, ImportField.file, ImportIssueCode.tooManyRows));
        break;
      }

      final rowIssues = <ImportIssue>[];
      void problem(ImportField f, ImportIssueCode code, {String? value, int? other, bool warning = false}) =>
          rowIssues.add(ImportIssue(sheetRow, f, code,
              value: value, other: other, severity: warning ? ImportSeverity.warning : ImportSeverity.error));

      final number = values[ImportField.number];
      final block = values[ImportField.block];
      if (number == null) problem(ImportField.number, ImportIssueCode.missingNumber);

      int? floor;
      final floorText = values[ImportField.floor];
      if (floorText != null) {
        floor = int.tryParse(floorText) ?? _groundFloor(floorText);
        if (floor == null) problem(ImportField.floor, ImportIssueCode.invalidNumber, value: floorText);
      }

      double? area;
      final areaText = values[ImportField.carpetArea];
      if (areaText != null) {
        area = double.tryParse(areaText.replaceAll(',', ''));
        if (area == null || area <= 0) {
          problem(ImportField.carpetArea, ImportIssueCode.invalidNumber, value: areaText);
          area = null;
        }
      }

      String? phone(ImportField phoneField, ImportField nameField) {
        final raw = values[phoneField];
        if (raw == null) {
          if (values[nameField] != null) problem(nameField, ImportIssueCode.nameWithoutPhone, warning: true);
          return null;
        }
        final normalised = normalizeIndianMobile(raw);
        if (normalised == null) problem(phoneField, ImportIssueCode.invalidPhone, value: raw);
        return normalised;
      }

      final ownerPhone = phone(ImportField.ownerPhone, ImportField.ownerName);
      final tenantPhone = phone(ImportField.tenantPhone, ImportField.tenantName);
      if (ownerPhone != null && ownerPhone == tenantPhone) {
        problem(ImportField.tenantPhone, ImportIssueCode.samePhoneTwice, value: values[ImportField.tenantPhone]);
      }

      var balance = 0;
      final balanceText = values[ImportField.openingBalance];
      if (balanceText != null) {
        final paise = rupeesToPaise(balanceText);
        if (paise == null) {
          problem(ImportField.openingBalance, ImportIssueCode.invalidAmount, value: balanceText);
        } else {
          balance = paise;
        }
      }

      if (number != null) {
        final key = '${block?.toLowerCase() ?? ''}|${number.toLowerCase()}';
        final first = seen[key];
        if (first != null) {
          problem(ImportField.number, ImportIssueCode.duplicateFlat,
              value: block == null ? number : '$block-$number', other: first);
        } else {
          seen[key] = sheetRow;
        }
      }

      issues.addAll(rowIssues);
      if (number != null) {
        rows.add(UnitImportRow(
          sheetRow: sheetRow,
          block: block,
          number: number,
          floor: floor,
          carpetAreaSqft: area,
          unitType: values[ImportField.unitType],
          ownerName: values[ImportField.ownerName],
          ownerPhone: ownerPhone,
          tenantName: values[ImportField.tenantName],
          tenantPhone: tenantPhone,
          openingBalancePaise: balance,
        ));
      }
    }

    if (rows.isEmpty && issues.isEmpty) {
      issues.add(const ImportIssue(0, ImportField.file, ImportIssueCode.empty));
    }
    return UnitImportPreview(rows, issues);
  }

  static int? _groundFloor(String text) =>
      const {'g', 'ground', 'gf', 'groundfloor'}.contains(text.toLowerCase().replaceAll(' ', '')) ? 0 : null;

  /// Cell contents as trimmed text, or null when blank. Whole numbers stored
  /// as decimals (Excel's default for 9876543210) lose the ".0".
  static String? _cellText(Data? cell) {
    final value = cell?.value;
    final text = switch (value) {
      null => null,
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) =>
        value == value.truncateToDouble() && value.abs() < 1e15 ? value.toInt().toString() : value.toString(),
      TextCellValue(:final value) => value.toString(), // joins rich-text runs
      _ => value.toString(),
    };
    final trimmed = text?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

/// 98765 43210, +91-98765-43210, 09876543210 → +919876543210. Null if not a
/// valid Indian mobile number.
String? normalizeIndianMobile(String raw) {
  var digits = raw.replaceAll(RegExp(r'[\s\-().]'), '');
  if (digits.startsWith('+91')) {
    digits = digits.substring(3);
  } else if (digits.length == 12 && digits.startsWith('91')) {
    digits = digits.substring(2);
  } else if (digits.length == 11 && digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? '+91$digits' : null;
}

/// "₹1,23,456.50", "Rs. 1200", "-1200" → paise. Null if not an amount.
/// Done on the text, never through double, so no rounding errors.
int? rupeesToPaise(String raw) {
  var text = raw.replaceAll(RegExp(r'(₹|rs\.?|inr|,|\s)', caseSensitive: false), '');
  var negative = false;
  if (text.startsWith('(') && text.endsWith(')')) {
    negative = true; // accounting style (1,200)
    text = text.substring(1, text.length - 1);
  }
  if (text.startsWith('-')) {
    negative = !negative;
    text = text.substring(1);
  }
  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final paise = int.parse(match.group(1)!) * 100 + int.parse((match.group(2) ?? '0').padRight(2, '0'));
  return negative ? -paise : paise;
}
