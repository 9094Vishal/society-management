import 'package:aangan_core/aangan_core.dart';
import 'package:aangan_mobile/app.dart';
import 'package:aangan_mobile/features/guard/new_visitor_screen.dart';
import 'package:aangan_mobile/features/session/membership_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCamera implements PhotoCapture {
  @override
  Future<List<int>?> take() async => [0xFF, 0xD8, 0xFF];
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> logIn(WidgetTester tester, DemoCommunityRepository community) async {
  tester.view.physicalSize = const Size(480, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      demoMembershipsProvider.overrideWithValue([demoMemberships.first]),
      communityRepositoryProvider.overrideWithValue(community),
      photoCaptureProvider.overrideWithValue(FakeCamera()),
    ],
    child: const AanganMobileApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('phone')), '9876543210');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('otp')), '123456');
  await tester.tap(find.byKey(const Key('submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('raise a complaint with a photo; reopen when not fixed; confirm with a rating', (tester) async {
    final community = DemoCommunityRepository();
    await logIn(tester, community);

    await tester.tap(find.text('Helpdesk'));
    await tester.pumpAndSettle();
    expect(find.text('No complaints.'), findsOneWidget);
    await tapKey(tester, 'raise-ticket');
    await tapKey(tester, 'submit-ticket');
    expect(find.text('What is it about? Required'), findsOneWidget); // category required
    await tapKey(tester, 'category-Lift');
    await tester.enterText(find.byKey(const Key('ticket-description')), 'Lift stuck on 3rd floor');
    await tapKey(tester, 'ticket-photo');
    expect(find.text('1 photo'), findsOneWidget);
    await tapKey(tester, 'submit-ticket');
    expect(find.text('Complaint #1 raised.'), findsOneWidget);
    expect(find.text('Lift · A-101'), findsOneWidget);
    expect(community.tickets.single.photoPaths, hasLength(1));

    await tapKey(tester, 'ticket-1');
    expect(find.byKey(const Key('ticket-status')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('comment')), 'Please hurry, elderly parents');
    await tapKey(tester, 'send-comment');
    expect(find.text('Please hurry, elderly parents'), findsOneWidget);

    // The office resolves it; the resident says it is still not fixed.
    final id = community.tickets.single.id;
    await community.act(id, TicketAction.assign, assignee: 'demo-manager');
    await community.act(id, TicketAction.resolve, note: 'Reset the controller');
    await tester.pumpAndSettle();
    await tapKey(tester, 'not-fixed');
    await tester.enterText(find.byKey(const Key('reopen-note')), 'Lift jerks between floors');
    await tapKey(tester, 'confirm-reopen');
    expect(tester.widget<Text>(find.byKey(const Key('ticket-status'))).data, 'Reopened');

    // Resolved again; now confirmed with 4 stars.
    await community.act(id, TicketAction.resolve);
    await tester.pumpAndSettle();
    await tapKey(tester, 'fixed');
    await tapKey(tester, 'star-4');
    await tapKey(tester, 'confirm-fixed');
    expect(tester.widget<Text>(find.byKey(const Key('ticket-status'))).data, 'Closed');
    expect(community.tickets.single.rating, 4);
    expect(find.byKey(const Key('comment')), findsNothing); // closed: no more comments
  });

  testWidgets('emergency broadcasts and pinned notices show on Home; reading marks them read', (tester) async {
    final community = DemoCommunityRepository();
    await community.publish('demo-society', const NewNotice(title: 'Water cut Sunday', body: '10 am to 2 pm', pinned: true));
    await logIn(tester, community);
    expect(find.text('Water cut Sunday'), findsOneWidget);

    await community.publish('demo-society', const NewNotice(title: 'Fire in B wing', body: 'Use the A-wing stairs', emergency: true));
    await tester.pumpAndSettle();
    expect(find.text('EMERGENCY: Fire in B wing'), findsOneWidget);

    await tapKey(tester, 'open-notices');
    final title = tester.widget<Text>(find.descendant(of: find.byKey(const Key('notice-Water cut Sunday')), matching: find.text('Water cut Sunday')));
    expect(title.style?.fontWeight, FontWeight.w700); // unread
    await tapKey(tester, 'notice-Water cut Sunday');
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('10 am to 2 pm')), findsOneWidget);
    expect(await community.readNoticeIds(), hasLength(1));
  });
}
