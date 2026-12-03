import 'package:aangan_admin/main.dart';
import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openConsole(WidgetTester tester, DemoCommunityRepository community) async {
  tester.view.physicalSize = const Size(1440, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      societyRepositoryProvider.overrideWithValue(DemoSocietyRepository(memberships: const [
        Membership(id: 'm1', societyId: 'soc', societyName: 'Green Meadows', role: MemberRole.committee),
      ])),
      communityRepositoryProvider.overrideWithValue(community),
    ],
    child: const AanganAdminApp(),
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
  testWidgets('send a notice to one block, and an emergency broadcast to everyone', (tester) async {
    final community = DemoCommunityRepository();
    await openConsole(tester, community);
    await tester.tap(find.text('Notices'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new-notice')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('notice-title')), 'A-wing lift service');
    await tester.enterText(find.byKey(const Key('notice-body')), 'Lift off 2-4 pm');
    await tester.tap(find.text('Chosen blocks'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('aud-block-A')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('send-notice')));
    await tester.pumpAndSettle();
    expect(find.text('Notice sent.'), findsOneWidget);
    expect(community.notices.single.audienceBlocks, ['block-a']);
    expect(find.text('Read by 0 of 40'), findsOneWidget);

    await tester.tap(find.byKey(const Key('emergency')));
    await tester.pumpAndSettle();
    expect(find.textContaining('even at night'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('notice-title')), 'Gas leak near B wing');
    await tester.tap(find.byKey(const Key('send-notice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-emergency')));
    await tester.pumpAndSettle();
    final e = community.notices.firstWhere((n) => n.emergency);
    expect([e.pinned, e.audienceBlocks, e.audienceRoles], [true, null, null]); // everyone, pinned
  });

  testWidgets('the committee assigns, starts and resolves a complaint; the dashboard counts it', (tester) async {
    final community = DemoCommunityRepository();
    await community.raise('soc', unitId: 'u1', categoryId: 'cat-plumbing', description: 'Leak under sink');
    await openConsole(tester, community);
    expect(tester.widget<Text>(find.byKey(const Key('kpi-open-complaints'))).data, '1');

    await tester.tap(find.text('Helpdesk'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('admin-ticket-status-1'))).data, 'Open');
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('assignee')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Society manager').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('do-assign')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('dialog-status'))).data, 'Assigned');
    await tester.tap(find.byKey(const Key('do-start')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('resolution')), 'Replaced the washer');
    await tester.tap(find.byKey(const Key('do-resolve')));
    await tester.pumpAndSettle();
    expect(community.tickets.single.status, TicketStatus.resolved);
    expect(find.text('• resolved: Replaced the washer'), findsOneWidget);
  });
}
