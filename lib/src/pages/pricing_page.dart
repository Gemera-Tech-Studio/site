import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../content.dart';
import '../design/action_button.dart';
import '../design/reveal.dart';
import '../design/rich_copy.dart';
import '../design/site_scaffold.dart';
import '../design/tokens.dart';

/// /pricing: the three plans in detail. Prices and contents are undecided
/// (TODO in content.dart) and show as written there.
class PricingPage extends StatelessWidget {
  const PricingPage({super.key});

  @override
  Widget build(BuildContext context) => SiteScaffold(
    builder: (context, viewport, compact) => Padding(
      padding: EdgeInsets.only(top: pageTop(compact), bottom: 120),
      child: SiteColumn(
        compact: compact,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(
              child: SectionTitle(SiteCopy.pricingTitle, compact: compact),
            ),
            const SizedBox(height: 12),
            Reveal(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  SiteCopy.pricingIntro,
                  style: compact ? GtsType.bodyCompact : GtsType.body,
                ),
              ),
            ),
            SizedBox(height: compact ? 32 : 56),
            if (compact)
              Column(
                children: [
                  for (final (i, p) in plans.indexed) ...[
                    if (i > 0) const SizedBox(height: 20),
                    Reveal(child: PlanCard(plan: p, compact: true)),
                  ],
                ],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, p) in plans.indexed) ...[
                      if (i > 0) const SizedBox(width: 24),
                      Expanded(
                        child: Reveal(
                          delay: Duration(milliseconds: 120 * i),
                          child: PlanCard(plan: p, compact: false),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.compact});

  final Plan plan;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final body = compact ? GtsType.bodyCompact : GtsType.body;
    return Container(
      padding: EdgeInsets.all(compact ? 24 : 32),
      decoration: BoxDecoration(
        color: GtsColors.paper,
        border: Border.all(color: GtsColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.label,
            style: GtsType.columnLabel.copyWith(color: GtsColors.accent),
          ),
          const SizedBox(height: 8),
          Text(
            plan.price,
            style: GtsType.sectionTitleCompact.copyWith(
              color: GtsColors.grey700,
            ),
          ),
          const SizedBox(height: 16),
          RichCopy(
            plan.summary,
            style: body,
            highlight: compact ? GtsType.highlightCompact : GtsType.highlight,
          ),
          const SizedBox(height: 20),
          for (final item in plan.includes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6, right: 10),
                    child: Icon(Icons.check, size: 18, color: GtsColors.accent),
                  ),
                  Expanded(child: Text(item, style: body)),
                ],
              ),
            ),
          const SizedBox(height: 24),
          if (!compact) const Spacer(),
          ActionButton(
            label: SiteCopy.pricingCta,
            style: ActionButtonStyle.outlined,
            width: null,
            height: compact ? GtsLayout.touchTarget : GtsLayout.controlHeight,
            onPressed: () => GoRouter.of(context).go(
              Uri(
                path: SitePaths.contact,
                queryParameters: {'plan': plan.id},
              ).toString(),
            ),
          ),
        ],
      ),
    );
  }
}
