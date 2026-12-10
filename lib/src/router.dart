import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'content.dart';
import 'pages/contact_page.dart';
import 'pages/home_page.dart';
import 'pages/info_page.dart';
import 'pages/pricing_page.dart';

/// Pages swap in place, as a website's do, rather than sliding like an app's.
Page<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage(key: state.pageKey, child: child);

GoRouter buildSiteRouter({String initialLocation = SitePaths.home}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: SitePaths.home,
      pageBuilder: (_, s) => _page(s, const HomePage()),
    ),
    GoRoute(
      path: SitePaths.solutions,
      pageBuilder: (_, s) => _page(s, const InfoPage.solutions()),
    ),
    GoRoute(
      path: SitePaths.pricing,
      pageBuilder: (_, s) => _page(s, const PricingPage()),
    ),
    GoRoute(
      path: SitePaths.contact,
      pageBuilder: (_, s) =>
          _page(s, ContactPage(plan: s.uri.queryParameters['plan'])),
    ),
    GoRoute(
      path: SitePaths.about,
      pageBuilder: (_, s) => _page(s, const InfoPage.about()),
    ),
  ],
  // An unknown address lands on the home page rather than an error.
  redirect: (_, s) =>
      SitePaths.all.contains(s.uri.path) ? null : SitePaths.home,
);
