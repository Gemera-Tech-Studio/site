import 'package:flutter/material.dart';

import '../content.dart';
import '../design/site_scaffold.dart';
import '../sections/pillars_section.dart';

/// A title, an optional intro and a row of labelled columns — the
/// structure /about and /solutions share until their copy is written.
class InfoPage extends StatelessWidget {
  const InfoPage({
    super.key,
    required this.title,
    this.intro,
    required this.sections,
  });

  /// /about.
  const InfoPage.about({super.key})
    : title = SiteCopy.aboutTitle,
      intro = null,
      sections = SiteCopy.aboutSections;

  /// /solutions.
  const InfoPage.solutions({super.key})
    : title = SiteCopy.solutionsTitle,
      intro = SiteCopy.solutionsIntro,
      sections = SiteCopy.solutionsSections;

  final String title;
  final String? intro;
  final List<Pillar> sections;

  @override
  Widget build(BuildContext context) => SiteScaffold(
    builder: (context, viewport, compact) => PillarsSection(
      title: title,
      intro: intro,
      pillars: sections,
      compact: compact,
      padding: EdgeInsets.only(top: pageTop(compact), bottom: 120),
    ),
  );
}
