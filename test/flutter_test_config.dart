import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gts_site/src/design/tokens.dart';

/// Loads Titillium Web before every test file, so text measures as it does
/// in the browser rather than with flutter_test's one-em-per-glyph font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final titillium = FontLoader(GtsType.family);
  for (final weight in const ['Light', 'Regular', 'SemiBold', 'Bold']) {
    final bytes = File(
      'assets/fonts/TitilliumWeb-$weight.ttf',
    ).readAsBytesSync();
    titillium.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await titillium.load();
  await testMain();
}
