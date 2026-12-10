import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gts_site/src/content.dart';
import 'package:gts_site/src/design/rich_copy.dart';

import 'helpers.dart';

void main() {
  for (final (name, size) in [('desktop', desktop), ('phone', phone)]) {
    testWidgets('home renders every section on $name', (tester) async {
      await pumpSite(tester, size: size);

      expect(copy(SiteCopy.wordmarkPrimary), findsWidgets);
      expect(copy(SiteCopy.heroKicker), findsOneWidget);
      expect(copy(SiteCopy.heroTitle), findsOneWidget);
      expect(find.text(SiteCopy.seePlans), findsOneWidget);
      expect(find.text(SiteCopy.getInTouch), findsOneWidget);
      expect(copy(SiteCopy.problemTitle), findsOneWidget);
      for (final p in SiteCopy.problemPillars) {
        expect(find.text(p.label), findsOneWidget);
        // The plans reuse some pillar copy (as the design does).
        expect(copy(RichCopy.plain(p.body)), findsWidgets);
      }
      expect(find.text(SiteCopy.seePricing), findsOneWidget);
      expect(copy(SiteCopy.dashboardTitle), findsOneWidget);
      expect(find.text(SiteCopy.dashboardPlaceholder), findsOneWidget);
      expect(copy(SiteCopy.plansTitle), findsOneWidget);
      for (final p in plans) {
        expect(find.text(p.label), findsOneWidget);
      }
      expect(find.text(SiteCopy.getStarted), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('desktop nav shows the four destinations', (tester) async {
    await pumpSite(tester);
    for (final d in NavDestination.values) {
      expect(find.text(d.label), findsOneWidget);
    }
  });

  testWidgets('See pricing opens /pricing', (tester) async {
    final site = await pumpSite(tester);
    // Centre it: the nav bar floats over the top of the page.
    await Scrollable.ensureVisible(
      tester.element(find.text(SiteCopy.seePricing)),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(SiteCopy.seePricing));
    await tester.pumpAndSettle();
    expect(site.path, SitePaths.pricing);
  });

  testWidgets('Get in touch opens /contact', (tester) async {
    final site = await pumpSite(tester);
    await tester.tap(find.text(SiteCopy.getInTouch));
    await tester.pumpAndSettle();
    expect(site.path, SitePaths.contact);
  });

  testWidgets('See plans scrolls to the plans section', (tester) async {
    final site = await pumpSite(tester);
    final title = copy(SiteCopy.plansTitle);
    final before = tester.getTopLeft(title).dy;
    await tester.tap(find.text(SiteCopy.seePlans));
    await tester.pumpAndSettle();
    expect(site.path, SitePaths.home);
    expect(tester.getTopLeft(title).dy, lessThan(before));
  });

  group('email capture', () {
    Future<void> submit(WidgetTester tester, String email) async {
      final field = find.widgetWithText(TextField, SiteCopy.emailHint);
      await tester.ensureVisible(field);
      await tester.enterText(field, email);
      await tester.tap(find.text(SiteCopy.getStarted));
      await tester.pumpAndSettle();
    }

    testWidgets('posts the address with source gts-home', (tester) async {
      final site = await pumpSite(tester);
      await submit(tester, ' owner@example.com ');
      expect(site.enquiries.posted, [
        {'email': 'owner@example.com', 'source': 'gts-home'},
      ]);
      expect(find.text(SiteCopy.emailReceived), findsOneWidget);
    });

    testWidgets('refuses an implausible address without posting', (
      tester,
    ) async {
      final site = await pumpSite(tester);
      await submit(tester, 'not-an-email');
      expect(site.enquiries.posted, isEmpty);
      expect(find.text(SiteCopy.emailInvalid), findsOneWidget);
    });

    testWidgets('shows the service refusal', (tester) async {
      final site = await pumpSite(
        tester,
        enquiries: FakeEnquiries(status: 400, body: '{"error":"Nope"}'),
      );
      await submit(tester, 'owner@example.com');
      expect(site.enquiries.posted, hasLength(1));
      expect(find.text('Nope'), findsOneWidget);
    });

    testWidgets('says when the service is unreachable', (tester) async {
      await pumpSite(tester, enquiries: FakeEnquiries(status: 503, body: ''));
      await submit(tester, 'owner@example.com');
      expect(find.text(SiteCopy.sendFailed), findsOneWidget);
    });
  });
}
