import 'dart:typed_data';

import 'package:aangan_admin/files.dart';
import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hands the screen whatever file the test queues up, and records saves.
class FakeFiles implements FileService {
  final picks = <Uint8List?>[];
  final saved = <String, List<int>>{};

  @override
  Future<Uint8List?> pickExcel() async => picks.removeAt(0);

  @override
  Future<void> save(String fileName, List<int> bytes) async => saved[fileName] = bytes;
}

Uint8List sheet(List<List<String>> rows) {
  final book = Excel.createExcel();
  final name = book.getDefaultSheet()!;
  book.appendRow(name, [for (final h in UnitImport.headers.values) TextCellValue(h)]);
  for (final r in rows) {
    book.appendRow(name, [for (final c in r) c.isEmpty ? null : TextCellValue(c)]);
  }
  return Uint8List.fromList(book.encode()!);
}

void main() {
  testWidgets('set up a society, then import flats from Excel', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final files = FakeFiles();
    await tester.pumpWidget(ProviderScope(
      overrides: [fileServiceProvider.overrideWithValue(files)],
      child: const AanganAdminApp(),
    ));
    await tester.pumpAndSettle();

    // Log in (demo mode).
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    // No society yet: the setup form. Name and city are required.
    expect(find.text('Set up your society'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-society')));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(2));

    await tester.enterText(find.byKey(const Key('society-name')), 'Sunrise Heights');
    await tester.enterText(find.byKey(const Key('society-city')), 'Ahmedabad');
    await tester.tap(find.byKey(const Key('society-state')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gujarat').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create-society')));
    await tester.pumpAndSettle();

    // Straight into the console for the new society.
    expect(find.text('Sunrise Heights'), findsOneWidget);
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No flats yet'), findsOneWidget);

    // The template downloads as a real workbook.
    await tester.tap(find.byKey(const Key('download-template')));
    await tester.pumpAndSettle();
    expect(UnitImport.parse(files.saved['aangan-flats-template.xlsx']!).issues.single.code, ImportIssueCode.empty);

    // A sheet with a mistake: the preview explains it and import is blocked.
    files.picks.add(sheet([
      ['A', '101', '1', '850', '2BHK', 'Meera Joshi', '98000 00001', '', '', '5000'],
      ['A', '102', '1', '900', '2BHK', 'Kiran Shah', '12345', '', '', ''],
    ]));
    await tester.tap(find.byKey(const Key('import-excel')));
    await tester.pumpAndSettle();
    expect(find.text('Check before importing'), findsOneWidget);
    expect(find.text('1 problem to fix'), findsOneWidget);
    expect(find.textContaining('"12345" isn\'t a valid 10-digit mobile number'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('confirm-import'))).onPressed, isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No flats yet'), findsOneWidget);

    // The fixed sheet imports.
    files.picks.add(sheet([
      ['A', '101', '1', '850', '2BHK', 'Meera Joshi', '98000 00001', 'Arjun Rao', '9800000002', '5000'],
      ['A', '102', '1', '900', '2BHK', 'Kiran Shah', '9800000003', '', '', ''],
      ['', 'Shop 1', '0', '300', 'Shop', 'Nita Desai', '', '', '', ''],
    ]));
    await tester.tap(find.byKey(const Key('import-excel')));
    await tester.pumpAndSettle();
    expect(find.text('3 flats'), findsOneWidget);
    expect(find.text('2 owners to invite'), findsOneWidget);
    expect(find.text('1 tenant to invite'), findsOneWidget);
    expect(find.text('1 warning'), findsOneWidget); // Nita has no mobile
    await tester.tap(find.byKey(const Key('confirm-import')));
    await tester.pumpAndSettle();

    expect(find.text('Imported: 3 new flats, 0 updated, 3 invites.'), findsOneWidget);
    expect(find.text('3 flats'), findsOneWidget);
    expect(find.text('A-101'), findsOneWidget);
    expect(find.text('Meera Joshi'), findsOneWidget);
    expect(find.text('Shop 1'), findsOneWidget);
  });
}
