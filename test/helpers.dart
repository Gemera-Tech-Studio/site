import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gts_site/main.dart';
import 'package:gts_site/src/enquiry_client.dart';
import 'package:gts_site/src/router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const desktop = Size(1280, 832);
const phone = Size(390, 844);

/// Records what the site posts and answers with [status].
class FakeEnquiries {
  FakeEnquiries({this.status = 201, this.body = '{"ok":true}'});

  int status;
  String body;
  final posted = <Map<String, dynamic>>[];

  late final client = MockClient((request) async {
    posted.add(jsonDecode(request.body) as Map<String, dynamic>);
    return http.Response(body, status);
  });
}

class SiteHarness {
  SiteHarness(this.enquiries, this.router);
  final FakeEnquiries enquiries;
  final GoRouter router;

  String get path => router.routerDelegate.currentConfiguration.uri.path;
  Uri get uri => router.routerDelegate.currentConfiguration.uri;
}

/// Pumps the whole site at [location] on a [size] screen.
Future<SiteHarness> pumpSite(
  WidgetTester tester, {
  String location = '/',
  Size size = desktop,
  FakeEnquiries? enquiries,
}) async {
  final fake = enquiries ?? FakeEnquiries();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = buildSiteRouter(initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerProvider.overrideWithValue(router),
        enquiryClientProvider.overrideWithValue(
          EnquiryClient(
            client: fake.client,
            endpoint: Uri.parse('https://gts.test/api/enquiries'),
          ),
        ),
      ],
      child: const GtsSite(),
    ),
  );
  await tester.pumpAndSettle();
  return SiteHarness(fake, router);
}

/// Finds text whether it is drawn as plain or rich text.
Finder copy(String text) => find.text(text, findRichText: true);
