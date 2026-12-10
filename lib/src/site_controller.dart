import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'content.dart';
import 'design/tokens.dart';

/// The home page's sections, in order — the anchors controls scroll to.
enum HomeSection { hero, problem, dashboard, plans, getStarted }

/// Whether the compact navbar's menu is open.
final siteMenuProvider = NotifierProvider<SiteMenu, bool>(SiteMenu.new);

class SiteMenu extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle() => state = !state;
  void close() {
    if (state) state = false;
  }
}

/// Owns the home page's anchors and the cross-page navigation the buttons
/// do. Each page owns its own scroll controller.
final siteNavigatorProvider = Provider<SiteNavigator>((ref) {
  final navigator = SiteNavigator();
  ref.onDispose(navigator.dispose);
  return navigator;
});

class SiteNavigator {
  final emailFocus = FocusNode(debugLabel: 'get-started-email');

  final Map<HomeSection, GlobalKey> _anchors = {
    for (final s in HomeSection.values) s: GlobalKey(debugLabel: s.name),
  };

  GlobalKey anchorFor(HomeSection section) => _anchors[section]!;

  /// A home section to scroll to once the home page is next built — set
  /// when a control asks for one from another page.
  HomeSection? pendingSection;

  /// Scroll so [section]'s top meets the top of the window, or go home
  /// first and scroll there once it is built.
  Future<void> showHomeSection(
    BuildContext context,
    HomeSection section,
  ) async {
    final target = _anchors[section]!.currentContext;
    if (target == null || !target.mounted) {
      pendingSection = section;
      GoRouter.of(context).go(SitePaths.home);
      return;
    }
    await Scrollable.ensureVisible(
      target,
      duration: GtsMotion.scroll,
      curve: Curves.easeInOutCubic,
    );
  }

  /// Called by the home page once built.
  void revealPending(BuildContext context) {
    final section = pendingSection;
    if (section == null) return;
    pendingSection = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) showHomeSection(context, section);
    });
  }

  void dispose() => emailFocus.dispose();
}
