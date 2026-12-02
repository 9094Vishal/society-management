import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a resident manages people, vehicles, pets and directory privacy', (tester) async {
    tester.view.physicalSize = const Size(480, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: [demoMembershipsProvider.overrideWithValue([demoMemberships.first])],
      child: const AanganMobileApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '9876543210');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('otp')), '123456');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();

    await tapKey(tester, 'my-flat');
    expect(find.text('My flat · A-101'), findsOneWidget);
    expect(find.text('Meera Joshi (You)'), findsOneWidget);

    // Add family; a bad number is caught before anything is sent.
    await tapKey(tester, 'add-person');
    expect(find.text('Tenant'), findsOneWidget); // an owner may add tenants and family
    await tester.enterText(find.byKey(const Key('person-phone')), '12345');
    await tapKey(tester, 'save-person');
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('person-name')), 'Tara Kulkarni');
    await tester.enterText(find.byKey(const Key('person-phone')), '98111 00001');
    await tapKey(tester, 'save-person');
    expect(find.text('Invited. They join when they log in with this number.'), findsOneWidget);
    expect(find.text('Tara Kulkarni'), findsOneWidget);
    expect(find.text('Family · Invited. Joins when they log in.'), findsOneWidget);

    // Remove her again.
    await tester.tap(find.byTooltip('Remove').first);
    await tester.pumpAndSettle();
    expect(find.text('Remove Tara Kulkarni from this flat?'), findsOneWidget);
    await tapKey(tester, 'confirm-remove');
    expect(find.text('Tara Kulkarni'), findsNothing);

    // Vehicle: invalid number refused, valid one shown formatted.
    await tapKey(tester, 'add-vehicle');
    await tester.enterText(find.byKey(const Key('vehicle-number')), 'hello');
    await tapKey(tester, 'save-vehicle');
    expect(find.text('Enter a registration number like MH 12 AB 1234'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('vehicle-number')), 'mh12ab1234');
    await tapKey(tester, 'save-vehicle');
    expect(find.text('MH 12 AB 1234'), findsOneWidget);
    expect(find.text('No vehicles added.'), findsNothing);

    // Pet.
    await tapKey(tester, 'add-pet');
    await tester.enterText(find.byKey(const Key('pet-name')), 'Bruno');
    await tapKey(tester, 'save-pet');
    expect(find.text('Bruno'), findsOneWidget);
    expect(find.text('Dog'), findsOneWidget);

    // Directory: off by default; the phone switch only works once listed.
    SwitchListTile tile(String key) => tester.widget<SwitchListTile>(find.byKey(Key(key)));
    expect(tile('list-me').value, isFalse);
    expect(tile('show-phone').onChanged, isNull);
    await tapKey(tester, 'list-me');
    expect(tile('list-me').value, isTrue);
    await tapKey(tester, 'show-phone');
    expect(tile('show-phone').value, isTrue);

    await tapKey(tester, 'open-directory');
    expect(find.text('Society directory'), findsOneWidget);
    expect(find.text('Meera Joshi'), findsOneWidget);
    expect(find.text('+919876543210'), findsOneWidget);
    expect(find.text('Asha Patil'), findsOneWidget);
  });
}
