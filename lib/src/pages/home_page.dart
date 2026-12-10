import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../content.dart';
import '../design/action_button.dart';
import '../design/reveal.dart';
import '../design/site_scaffold.dart';
import '../design/tokens.dart';
import '../sections/dashboard_section.dart';
import '../sections/email_capture.dart';
import '../sections/hero_section.dart';
import '../sections/pillars_section.dart';
import '../site_controller.dart';

/// The home page, top to bottom as the frame "GTS v1 home": hero, the
/// problem (ROI / COST / EXPERTISE), the dashboard video, the plans, and
/// the email capture. Vertical rhythm is the frame's, measured at 1280.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(siteNavigatorProvider).revealPending(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final navigator = ref.watch(siteNavigatorProvider);
    Widget anchor(HomeSection s, Widget child) =>
        KeyedSubtree(key: navigator.anchorFor(s), child: child);

    return SiteScaffold(
      builder: (context, viewport, compact) {
        final heroHeight = compact
            ? math.max(viewport.height * 0.9, GtsLayout.minCompactHeroHeight)
            : math.max(viewport.height, GtsLayout.minHeroHeight);
        final seePricing = ActionButton(
          label: SiteCopy.seePricing,
          style: ActionButtonStyle.outlined,
          height: compact ? GtsLayout.touchTarget : GtsLayout.controlHeight,
          onPressed: () => GoRouter.of(context).go(SitePaths.pricing),
        );
        return Column(
          children: [
            anchor(
              HomeSection.hero,
              HeroSection(height: heroHeight, compact: compact),
            ),
            anchor(
              HomeSection.problem,
              PillarsSection(
                title: SiteCopy.problemTitle,
                pillars: SiteCopy.problemPillars,
                compact: compact,
                under: seePricing,
                padding: EdgeInsets.only(
                  top: compact ? 48 : 98,
                  bottom: compact ? 96 : 360,
                ),
              ),
            ),
            anchor(HomeSection.dashboard, DashboardSection(compact: compact)),
            anchor(
              HomeSection.plans,
              PillarsSection(
                title: SiteCopy.plansTitle,
                pillars: [for (final p in plans) Pillar(p.label, p.summary)],
                compact: compact,
                padding: EdgeInsets.only(
                  top: compact ? 64 : 97,
                  bottom: compact ? 72 : 210,
                ),
              ),
            ),
            anchor(
              HomeSection.getStarted,
              Padding(
                padding: EdgeInsets.only(
                  left: compact ? GtsLayout.compactGutter : GtsLayout.minGutter,
                  right: compact
                      ? GtsLayout.compactGutter
                      : GtsLayout.minGutter,
                  bottom: compact ? 56 : 58,
                ),
                child: Center(
                  child: Reveal(child: EmailCapture(compact: compact)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
