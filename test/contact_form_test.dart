import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gts_site/src/content.dart';

import 'helpers.dart';

void main() {
  Finder field(String hint) => find.widgetWithText(TextField, hint);

  Future<void> fill(WidgetTester tester, String hint, String value) async {
    await tester.ensureVisible(field(hint));
    await tester.enterText(field(hint), value);
  }

  Future<void> send(WidgetTester tester) async {
    final button = find.text(SiteCopy.submit);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('blank form is refused without posting', (tester) async {
    final site = await pumpSite(tester, location: SitePaths.contact);
    await send(tester);
    expect(site.enquiries.posted, isEmpty);
    expect(find.text(SiteCopy.nameRequired), findsOneWidget);
  });

  testWidgets('implausible contact is refused', (tester) async {
    final site = await pumpSite(tester, location: SitePaths.contact);
    await fill(tester, SiteCopy.fieldName, 'Ada');
    await fill(tester, SiteCopy.fieldContact, 'abc');
    await fill(tester, SiteCopy.fieldMessage, 'A dashboard');
    await send(tester);
    expect(site.enquiries.posted, isEmpty);
    expect(find.text(SiteCopy.contactInvalid), findsOneWidget);
  });

  for (final (name, size) in [('desktop', desktop), ('phone', phone)]) {
    testWidgets('posts a contact enquiry with the chosen plan on $name', (
      tester,
    ) async {
      final site = await pumpSite(
        tester,
        location: '${SitePaths.contact}?plan=growth',
        size: size,
      );
      await fill(tester, SiteCopy.fieldName, ' Ada ');
      await fill(tester, SiteCopy.fieldContact, 'ada@example.com');
      await fill(tester, SiteCopy.fieldMessage, 'One dashboard for my shop');
      await send(tester);

      expect(site.enquiries.posted, hasLength(1));
      final body = site.enquiries.posted.single;
      expect(body['source'], 'gts-contact');
      expect(body['kind'], 'contact');
      expect(body['name'], 'Ada');
      expect(body['contact'], 'ada@example.com');
      expect(body['plan'], 'growth');
      expect(body['message'], 'One dashboard for my shop');
      expect(body.containsKey('company'), isFalse);
      expect(find.text(SiteCopy.formReceived), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an unknown plan in the link is ignored', (tester) async {
    final site = await pumpSite(
      tester,
      location: '${SitePaths.contact}?plan=enterprise',
    );
    await fill(tester, SiteCopy.fieldName, 'Ada');
    await fill(tester, SiteCopy.fieldContact, '+65 9123 4567');
    await fill(tester, SiteCopy.fieldMessage, 'Help');
    await send(tester);
    expect(site.enquiries.posted.single.containsKey('plan'), isFalse);
  });
}
