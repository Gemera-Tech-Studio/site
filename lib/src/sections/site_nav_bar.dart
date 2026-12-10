import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../content.dart';
import '../design/brand.dart';
import '../design/tokens.dart';
import '../site_controller.dart';

/// The sticky top bar: wordmark left, the four destinations centred.
///
/// On a compact window the destinations fold into a menu button whose
/// panel drops down under the bar. Fills its parent so the panel can
/// overlay the page; only the bar (and an open panel) take hits.
class SiteNavBar extends ConsumerWidget {
  const SiteNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.sizeOf(context);
    final compact = GtsLayout.isCompact(size);
    final path = GoRouterState.of(context).uri.path;
    final menuOpen = compact && ref.watch(siteMenuProvider);
    final barHeight = compact
        ? GtsLayout.compactNavBarHeight
        : GtsLayout.navBarHeight;

    void go(String to) {
      ref.read(siteMenuProvider.notifier).close();
      GoRouter.of(context).go(to);
    }

    final bar = ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: barHeight,
          decoration: BoxDecoration(
            color: GtsColors.navBar.withValues(alpha: 0.94),
            border: const Border(
              bottom: BorderSide(color: GtsColors.navBarStroke),
            ),
          ),
          child: compact
              ? _CompactBar(
                  menuOpen: menuOpen,
                  onHome: () => go(SitePaths.home),
                  onMenu: () => ref.read(siteMenuProvider.notifier).toggle(),
                )
              : _DesktopBar(path: path, onGo: go, width: size.width),
        ),
      ),
    );

    return Stack(
      children: [
        if (menuOpen)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ref.read(siteMenuProvider.notifier).close(),
              child: ColoredBox(
                color: GtsColors.grey900.withValues(alpha: 0.2),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: barHeight,
          child: _MenuPanel(open: menuOpen, path: path, onGo: go),
        ),
        Positioned(left: 0, right: 0, top: 0, child: bar),
      ],
    );
  }
}

class _DesktopBar extends StatelessWidget {
  const _DesktopBar({
    required this.path,
    required this.onGo,
    required this.width,
  });

  final String path;
  final ValueChanged<String> onGo;
  final double width;

  @override
  Widget build(BuildContext context) {
    // The wordmark sits 33 inside the content column (x 98 in the frame).
    final columnLeft = ((width - GtsLayout.contentWidth) / 2).clamp(
      GtsLayout.minGutter,
      double.infinity,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          left: columnLeft + 33 > width / 2
              ? GtsLayout.minGutter
              : columnLeft + 33,
          top: 0,
          bottom: 0,
          child: Center(child: _HomeLink(onTap: () => onGo(SitePaths.home))),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, d) in NavDestination.values.indexed) ...[
              if (i > 0) const SizedBox(width: 48),
              NavLink(
                label: d.label,
                active: path == d.path,
                onTap: () => onGo(d.path),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CompactBar extends StatelessWidget {
  const _CompactBar({
    required this.menuOpen,
    required this.onHome,
    required this.onMenu,
  });

  final bool menuOpen;
  final VoidCallback onHome;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: GtsLayout.compactGutter, right: 8),
    child: Row(
      children: [
        _HomeLink(onTap: onHome),
        const Spacer(),
        IconButton(
          tooltip: menuOpen ? 'Close menu' : 'Menu',
          onPressed: onMenu,
          iconSize: 28,
          color: GtsColors.grey700,
          icon: AnimatedSwitcher(
            duration: GtsMotion.standard,
            child: Icon(
              menuOpen ? Icons.close_rounded : Icons.menu_rounded,
              key: ValueKey(menuOpen),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.open,
    required this.path,
    required this.onGo,
  });

  final bool open;
  final String path;
  final ValueChanged<String> onGo;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: GtsMotion.standard,
    curve: GtsMotion.curve,
    alignment: Alignment.topCenter,
    child: !open
        ? const SizedBox(width: double.infinity)
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: GtsLayout.compactGutter,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: GtsColors.navBar,
              border: Border(bottom: BorderSide(color: GtsColors.navBarStroke)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final d in NavDestination.values)
                  SizedBox(
                    height: GtsLayout.touchTarget + 8,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: NavLink(
                        label: d.label,
                        active: path == d.path,
                        large: true,
                        onTap: () => onGo(d.path),
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}

class _HomeLink extends StatelessWidget {
  const _HomeLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: Semantics(
      link: true,
      child: GestureDetector(onTap: onTap, child: const Wordmark()),
    ),
  );
}

/// A navbar destination: small grey caps that darken on hover, with a red
/// rule growing under the hovered or current one.
class NavLink extends StatefulWidget {
  const NavLink({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.large = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool large;

  @override
  State<NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.large ? GtsType.navLabelLarge : GtsType.navLabel;
    final colour = widget.active
        ? GtsColors.navActive
        : _hovered
        ? GtsColors.navHover
        : GtsColors.navIdle;
    final marked = widget.active || _hovered;
    return FocusableActionDetector(
      onShowFocusHighlight: (v) => setState(() => _hovered = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Semantics(
          link: true,
          selected: widget.active,
          label: widget.label,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: GtsMotion.standard,
                      curve: GtsMotion.curve,
                      style: style.copyWith(color: colour),
                      child: Text(widget.label, textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: marked ? 1 : 0),
                      duration: GtsMotion.standard,
                      curve: GtsMotion.curve,
                      builder: (_, t, child) => Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(t, 1, 1),
                        child: child,
                      ),
                      child: Container(
                        height: 1,
                        color: widget.active
                            ? GtsColors.accent
                            : GtsColors.navHover,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
