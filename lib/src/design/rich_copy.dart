import 'package:flutter/widgets.dart';

/// Body copy with `**phrase**` set in [highlight] — how `content.dart`
/// marks the red phrases.
class RichCopy extends StatelessWidget {
  const RichCopy(
    this.source, {
    super.key,
    required this.style,
    required this.highlight,
    this.textAlign = TextAlign.start,
  });

  final String source;
  final TextStyle style;
  final TextStyle highlight;
  final TextAlign textAlign;

  /// Splits [source] into (text, highlighted) runs. An unmatched `**` is
  /// kept as text.
  static List<(String, bool)> runs(String source) {
    final parts = source.split('**');
    if (parts.length.isEven) return [(source, false)];
    return [
      for (final (i, p) in parts.indexed)
        if (p.isNotEmpty) (p, i.isOdd),
    ];
  }

  /// [source] without its markers — what a reader hears.
  static String plain(String source) => runs(source).map((r) => r.$1).join();

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (text, marked) in runs(source))
          TextSpan(text: text, style: marked ? highlight : style),
      ],
    ),
    style: style,
    textAlign: textAlign,
  );
}
