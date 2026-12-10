import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'src/design/tokens.dart';
import 'src/router.dart';

void main() {
  // Real paths (/contact), not fragments (/#/contact): shareable and
  // indexable. Hosting answers every path with index.html.
  usePathUrlStrategy();
  runApp(const ProviderScope(child: GtsSite()));
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = buildSiteRouter();
  ref.onDispose(router.dispose);
  return router;
});

class GtsSite extends ConsumerWidget {
  const GtsSite({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Gemera Tech Studio',
    debugShowCheckedModeBanner: false,
    routerConfig: ref.watch(routerProvider),
    theme: ThemeData(
      brightness: Brightness.light,
      fontFamily: GtsType.family,
      scaffoldBackgroundColor: GtsColors.paper,
      colorScheme: const ColorScheme.light(
        primary: GtsColors.accent,
        surface: GtsColors.paper,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: GtsColors.accent,
        selectionColor: GtsColors.accent.withValues(alpha: 0.2),
      ),
    ),
  );
}
