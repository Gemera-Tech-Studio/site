import 'package:flutter/material.dart';

import '../content.dart';
import '../design/reveal.dart';
import '../design/site_scaffold.dart';
import '../design/tokens.dart';
import '../sections/contact_form.dart';

/// /contact: the contact form. `?plan=<id>` preselects a plan.
class ContactPage extends StatelessWidget {
  const ContactPage({super.key, this.plan});

  final String? plan;

  @override
  Widget build(BuildContext context) => SiteScaffold(
    builder: (context, viewport, compact) => Padding(
      padding: EdgeInsets.only(top: pageTop(compact), bottom: 120),
      child: SiteColumn(
        compact: compact,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Reveal(
                  child: SectionTitle(SiteCopy.contactTitle, compact: compact),
                ),
                const SizedBox(height: 12),
                Reveal(
                  child: Text(
                    SiteCopy.contactIntro,
                    style: compact ? GtsType.bodyCompact : GtsType.body,
                  ),
                ),
                SizedBox(height: compact ? 28 : 44),
                Reveal(
                  child: ContactForm(compact: compact, initialPlan: plan),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
