import 'package:flutter/material.dart';

import '../sections/site_nav_bar.dart';
import 'tokens.dart';

/// Builds a page's content. [compact] is the phone and portrait-tablet
/// layout; [viewport] the window size.
typedef SitePageBuilder =
    Widget Function(BuildContext context, Size viewport, bool compact);

/// Every page's frame: one scrolling column under the sticky navbar.
class SiteScaffold extends StatefulWidget {
  const SiteScaffold({super.key, required this.builder});

  final SitePageBuilder builder;

  @override
  State<SiteScaffold> createState() => _SiteScaffoldState();
}

class _SiteScaffoldState extends State<SiteScaffold> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = GtsLayout.isCompact(size);
    return Scaffold(
      backgroundColor: GtsColors.paper,
      body: RawScrollbar(
        controller: _scroll,
        thumbColor: GtsColors.grey400.withValues(alpha: 0.6),
        thickness: 6,
        radius: const Radius.circular(3),
        padding: const EdgeInsets.all(2),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: widget.builder(context, size, compact),
                ),
              ),
              const Positioned.fill(child: SiteNavBar()),
            ],
          ),
        ),
      ),
    );
  }
}

/// A left-aligned section's column: 1150 wide and centred (x 65 … 1215 in
/// the frame), with a minimum gutter on narrower windows.
class SiteColumn extends StatelessWidget {
  const SiteColumn({super.key, required this.compact, required this.child});

  final bool compact;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? GtsLayout.compactGutter : GtsLayout.minGutter,
    ),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: GtsLayout.contentWidth),
        child: child,
      ),
    ),
  );
}

/// A section title, as "So you're a business owner…" sets it.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.text, {
    super.key,
    required this.compact,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final bool compact;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: textAlign,
      style: compact ? GtsType.sectionTitleCompact : GtsType.sectionTitle,
    ),
  );
}

/// Space at the top of a page other than home, below the navbar.
double pageTop(bool compact) =>
    compact ? GtsLayout.compactNavBarHeight + 40 : GtsLayout.navBarHeight + 90;
