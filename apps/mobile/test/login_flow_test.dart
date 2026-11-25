import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(List<Membership> memberships) => ProviderScope(
      overrides: [demoMembershipsProvider.overrideWithValue(memberships)],
      child: const AanganMobileApp(),
    );

Future<void> logIn(WidgetTester tester, {String otp = '123456'}) async {
  await tester.enterText(find.byKey(const Key('phone')), '9876543210');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('otp')), otp);
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('wrong OTP is refused; invalid numbers are refused', (tester) async {
    await tester.pumpWidget(app(demoMemberships));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone')), '12345');
    await tester.tap(find.byKey(const Key('submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);

    await logIn(tester, otp: '000000');
    expect(find.textContaining('Wrong OTP'), findsOneWidget);
  });

  testWidgets('with two memberships the person chooses, and can switch', (tester) async {
    await tester.pumpWidget(app(demoMemberships));
    await tester.pumpAndSettle();
    await logIn(tester);

    expect(find.text('Choose a society'), findsOneWidget);
    await tester.tap(find.byKey(const Key('membership-0')));
    await tester.pumpAndSettle();
    expect(find.text('Green Meadows'), findsOneWidget);
    expect(find.text('A-101'), findsOneWidget);
    expect(find.text('Pay now'), findsOneWidget);
    expect(find.text('₹3,450'), findsOneWidget);

    await tester.tap(find.byTooltip('Switch society'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('membership-1')));
    await tester.pumpAndSettle();
    expect(find.text('Sabarmati Residency · Guard'), findsOneWidget);
    expect(find.text('New visitor'), findsOneWidget);

    // Logging out forgets the choice.
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.text('Choose a society'), findsOneWidget);
  });

  testWidgets('with one membership the app opens it directly, with no switch button', (tester) async {
    await tester.pumpWidget(app([demoMemberships.first]));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.text('Pay now'), findsOneWidget);
    expect(find.byTooltip('Switch society'), findsNothing);
  });

  testWidgets('someone not yet added to a society is told what to do', (tester) async {
    await tester.pumpWidget(app(const []));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.textContaining('Ask your committee to add you'), findsOneWidget);
  });
}
