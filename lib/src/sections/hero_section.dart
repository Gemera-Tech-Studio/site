import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../content.dart';
import '../design/action_button.dart';
import '../design/tokens.dart';
import '../site_controller.dart';

/// "Tech shouldn't be expensive…" over the fan of thin grey rays.
///
/// The frame is 1280 × 832 (the bar included). Text and buttons keep their
/// distance from the frame's vertical centre; the rays scale with the
/// section so they always run from the edges toward the headline.
class HeroSection extends ConsumerStatefulWidget {
  const HeroSection({super.key, required this.height, required this.compact});

  final double height;
  final bool compact;

  @override
  ConsumerState<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends ConsumerState<HeroSection>
    with SingleTickerProviderStateMixin {
  /// The page-load entrance: rays draw outward, then the copy rises in.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _intro.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _intro.value = 1;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Animation<double> _phase(double from, double to) => CurvedAnimation(
    parent: _intro,
    curve: Interval(from, to, curve: GtsMotion.revealCurve),
  );

  @override
  Widget build(BuildContext context) {
    final navigator = ref.read(siteNavigatorProvider);
    final compact = widget.compact;
    final rays = _phase(0, 0.75);

    Widget rise(Widget child, double from) {
      final t = _phase(from, from + 0.45);
      return AnimatedBuilder(
        animation: t,
        builder: (_, c) => Opacity(
          opacity: t.value,
          child: Transform.translate(
            offset: Offset(0, (1 - t.value) * 16),
            child: c,
          ),
        ),
        child: child,
      );
    }

    final buttons = Wrap(
      alignment: WrapAlignment.center,
      spacing: 28,
      runSpacing: 16,
      children: [
        ActionButton(
          label: SiteCopy.seePlans,
          style: ActionButtonStyle.filled,
          height: compact ? GtsLayout.touchTarget : GtsLayout.controlHeight,
          onPressed: () =>
              navigator.showHomeSection(context, HomeSection.plans),
        ),
        ActionButton(
          label: SiteCopy.getInTouch,
          style: ActionButtonStyle.outlined,
          height: compact ? GtsLayout.touchTarget : GtsLayout.controlHeight,
          onPressed: () => GoRouter.of(context).go(SitePaths.contact),
        ),
      ],
    );

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: rays,
              builder: (_, _) =>
                  CustomPaint(painter: HeroRaysPainter(progress: rays.value)),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                left: compact ? GtsLayout.compactGutter : GtsLayout.minGutter,
                right: compact ? GtsLayout.compactGutter : GtsLayout.minGutter,
                top: compact
                    ? GtsLayout.compactNavBarHeight
                    : GtsLayout.navBarHeight / 2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  rise(
                    Text(
                      SiteCopy.heroKicker,
                      textAlign: TextAlign.center,
                      style: compact
                          ? GtsType.heroKickerCompact
                          : GtsType.heroKicker,
                    ),
                    0.25,
                  ),
                  SizedBox(height: compact ? 14 : 30),
                  rise(
                    Semantics(
                      header: true,
                      child: Text(
                        SiteCopy.heroTitle,
                        textAlign: TextAlign.center,
                        style: compact
                            ? GtsType.heroTitleCompact
                            : GtsType.heroTitle,
                      ),
                    ),
                    0.35,
                  ),
                  SizedBox(height: compact ? 36 : 40),
                  rise(buttons, 0.45),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The two fans of thin grey lines above and below the headline, as the
/// frame draws them: six from the top edge (just under the bar) toward the
/// centre, six from the bottom edge toward it, stopping short of the copy.
class HeroRaysPainter extends CustomPainter {
  HeroRaysPainter({this.progress = 1});

  /// 0 → nothing drawn; 1 → full length. Lines grow from the outer edge.
  final double progress;

  // (outer x, inner x) in the 1280 frame. Top lines run y 78 → 315; bottom
  // lines y 573 → 830, of a frame 832 tall.
  static const _top = [
    (86.0, 307.0),
    (312.0, 445.0),
    (564.0, 589.0),
    (792.0, 725.0),
    (1011.0, 870.0),
    (1207.0, 1016.0),
  ];
  static const _bottom = [
    (15.0, 277.0),
    (271.0, 423.0),
    (556.0, 586.0),
    (808.0, 734.0),
    (1047.0, 888.0),
    (1257.0, 1041.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final sx = size.width / GtsLayout.designWidth;
    final sy = size.height / GtsLayout.designHeight;
    final paint = Paint()
      ..color = GtsColors.rays
      ..strokeWidth = 0.8
      ..isAntiAlias = true;

    void line(double ox, double oy, double ix, double iy) {
      final outer = Offset(ox * sx, oy * sy);
      final inner = Offset(ix * sx, iy * sy);
      canvas.drawLine(outer, Offset.lerp(outer, inner, progress)!, paint);
    }

    for (final (o, i) in _top) {
      line(o, GtsLayout.navBarHeight, i, 315);
    }
    for (final (o, i) in _bottom) {
      line(o, 830, i, 573);
    }
  }

  @override
  bool shouldRepaint(HeroRaysPainter old) => old.progress != progress;
}
