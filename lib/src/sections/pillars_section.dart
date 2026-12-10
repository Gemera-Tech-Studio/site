import 'package:flutter/material.dart';

import '../content.dart';
import '../design/reveal.dart';
import '../design/rich_copy.dart';
import '../design/site_scaffold.dart';
import '../design/tokens.dart';

/// A titled row of three labelled columns — "So you're a business
/// owner…" (ROI / COST / EXPERTISE) and the plans (SOLO / GROWTH / SCALE).
///
/// Desktop: columns 391 apart, text inset 20 from the title. Compact: the
/// columns stack. [under] places a widget under one column (the frame's
/// "See pricing" sits under COST); stacked, it follows the last column.
class PillarsSection extends StatelessWidget {
  const PillarsSection({
    super.key,
    required this.title,
    required this.pillars,
    required this.compact,
    this.intro,
    this.under,
    this.underIndex = 1,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final List<Pillar> pillars;
  final bool compact;

  /// A paragraph between the title and the columns.
  final String? intro;
  final Widget? under;
  final int underIndex;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final columns = [
      for (final (i, p) in pillars.indexed)
        Reveal(
          delay: Duration(milliseconds: compact ? 0 : 120 * i),
          child: PillarColumn(
            pillar: p,
            compact: compact,
            under: !compact && i == underIndex ? under : null,
          ),
        ),
    ];
    return Padding(
      padding: padding,
      child: SiteColumn(
        compact: compact,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Reveal(child: SectionTitle(title, compact: compact)),
            if (intro != null) ...[
              const SizedBox(height: 12),
              Reveal(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Text(
                    intro!,
                    style: compact ? GtsType.bodyCompact : GtsType.body,
                  ),
                ),
              ),
            ],
            SizedBox(height: compact ? 28 : 52),
            if (compact) ...[
              for (final (i, c) in columns.indexed) ...[
                if (i > 0) const SizedBox(height: 28),
                c,
              ],
              if (under != null) ...[
                const SizedBox(height: 32),
                Reveal(child: under!),
              ],
            ] else
              LayoutBuilder(
                builder: (context, constraints) {
                  // Columns sit 391 apart in the frame; on a narrower
                  // window they share the width.
                  // The last takes what remains (the frame's third column
                  // runs past the title's right edge).
                  final stride = constraints.maxWidth >= GtsLayout.contentWidth
                      ? GtsLayout.columnStride
                      : constraints.maxWidth / columns.length;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, c) in columns.indexed)
                        if (i < columns.length - 1)
                          SizedBox(
                            width: stride,
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: c,
                            ),
                          )
                        else
                          Expanded(
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: c,
                            ),
                          ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// One labelled column: small grey caps, then the body with its red
/// phrases.
class PillarColumn extends StatelessWidget {
  const PillarColumn({
    super.key,
    required this.pillar,
    required this.compact,
    this.under,
  });

  final Pillar pillar;
  final bool compact;
  final Widget? under;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: compact ? 0 : GtsLayout.columnInset),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: GtsLayout.columnTextWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pillar.label,
            style: compact ? GtsType.columnLabelCompact : GtsType.columnLabel,
          ),
          const SizedBox(height: 2),
          RichCopy(
            pillar.body,
            style: compact ? GtsType.bodyCompact : GtsType.body,
            highlight: compact ? GtsType.highlightCompact : GtsType.highlight,
          ),
          if (under != null) ...[const SizedBox(height: 28), under!],
        ],
      ),
    ),
  );
}
