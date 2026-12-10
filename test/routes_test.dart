import 'package:flutter_test/flutter_test.dart';
import 'package:gts_site/src/content.dart';

import 'helpers.dart';

void main() {
  final titles = {
    SitePaths.pricing: SiteCopy.pricingTitle,
    SitePaths.contact: SiteCopy.contactTitle,
    SitePaths.about: SiteCopy.aboutTitle,
    SitePaths.solutions: SiteCopy.solutionsTitle,
  };

  for (final MapEntry(key: path, value: title) in titles.entries) {
    for (final (name, size) in [('desktop', desktop), ('phone', phone)]) {
      testWidgets('$path renders on $name', (tester) async {
        final site = await pumpSite(tester, location: path, size: size);
        expect(site.path, path);
        expect(copy(title), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('an unknown path lands on home', (tester) async {
    final site = await pumpSite(tester, location: '/nowhere/at/all');
    expect(site.path, SitePaths.home);
    expect(copy(SiteCopy.heroTitle), findsOneWidget);
  });

  testWidgets('desktop nav links open their pages', (tester) async {
    final site = await pumpSite(tester);
    for (final d in NavDestination.values) {
      await tester.tap(find.text(d.label));
      await tester.pumpAndSettle();
      expect(site.path, d.path);
    }
  });

  testWidgets('phone menu opens and navigates', (tester) async {
    final site = await pumpSite(tester, size: phone);
    expect(find.text(NavDestination.values.first.label), findsNothing);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(NavDestination.values.last.label));
    await tester.pumpAndSettle();
    expect(site.path, NavDestination.values.last.path);
  });

  testWidgets('pricing card asks about that plan', (tester) async {
    final site = await pumpSite(tester, location: SitePaths.pricing);
    final cta = find.text(SiteCopy.pricingCta).first;
    await tester.ensureVisible(cta);
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await tester.pumpAndSettle();
    expect(site.path, SitePaths.contact);
    expect(site.uri.queryParameters['plan'], plans.first.id);
  });
}
