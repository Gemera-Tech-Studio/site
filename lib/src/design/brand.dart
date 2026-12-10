import 'package:flutter/material.dart';

import '../content.dart';
import 'tokens.dart';

/// "GEMERA / TECH STUDIO": GEMERA in red, TECH STUDIO smaller in grey
/// beneath it (as the Figma frame draws it).
class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: SiteCopy.studioName,
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(SiteCopy.wordmarkPrimary, style: GtsType.wordmarkPrimary),
        const SizedBox(height: 1),
        Text(SiteCopy.wordmarkSecondary, style: GtsType.wordmarkSecondary),
      ],
    ),
  );
}
