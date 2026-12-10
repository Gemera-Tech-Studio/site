import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Colour tokens from the Figma frame "GTS v1 home".
///
/// The greys follow the frame's scale (light to dark, Bootstrap-style
/// steps); [copy] is the warmer mid-grey the column bodies are set in, and
/// [accent] the studio red. No widget carries a raw hex.
abstract final class GtsColors {
  /// Page background.
  static const paper = Color(0xFFF8F9FA);

  static const grey100 = Color(0xFFE9ECEF);
  static const grey200 = Color(0xFFDEE2E6);
  static const grey300 = Color(0xFFCED4DA);
  static const grey400 = Color(0xFFADB5BD);
  static const grey600 = Color(0xFF6C757D);
  static const grey700 = Color(0xFF495057);
  static const grey800 = Color(0xFF343A40);
  static const grey900 = Color(0xFF212529);

  /// Navbar labels, the wordmark's second line, field placeholders.
  static const copy = Color(0xFF969696);

  /// Gemera red: the wordmark, highlights, buttons.
  static const accent = Color(0xFFBF0603);

  // Roles, in terms of the scale above.
  static const navBar = grey100;
  static const navBarStroke = grey200;
  static const navIdle = copy;
  static const navHover = grey600;
  static const navActive = grey800;
  static const rays = grey400;
  static const columnLabel = grey300;
  static const heading = grey800;
  static const kicker = grey800;
  static const panelStroke = grey900;
  static const fieldStroke = grey400;
  static const ink = grey900;
}

/// Type scale, measured against the 1280-wide frame. Titillium Web
/// throughout; even leading so a line box sits the way it does in Figma.
abstract final class GtsType {
  static const family = 'TitilliumWeb';

  static const _base = TextStyle(
    fontFamily: family,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// "Tech shouldn't be expensive, complicated, or fragmented."
  static final heroKicker = _base.copyWith(
    fontSize: 33,
    fontWeight: FontWeight.w300,
    height: 1.4,
    color: GtsColors.kicker,
  );

  /// "One vendor. One price. Zero complexity."
  static final heroTitle = _base.copyWith(
    fontSize: 38,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: GtsColors.heading,
  );

  static final sectionTitle = _base.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: GtsColors.heading,
  );

  /// "ROI", "COST", "SOLO" — small caps over a column.
  static final columnLabel = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.2,
    color: GtsColors.columnLabel,
  );

  static final body = _base.copyWith(
    fontSize: 20.5,
    fontWeight: FontWeight.w300,
    height: 1.56,
    color: GtsColors.grey600,
  );

  /// A highlighted phrase inside [body].
  static final highlight = body.copyWith(
    fontWeight: FontWeight.w400,
    color: GtsColors.accent,
  );

  /// Button and input text.
  static final control = _base.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static final field = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: GtsColors.ink,
  );

  static final fieldHint = field.copyWith(color: GtsColors.copy);

  static final status = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: GtsColors.grey600,
  );

  static final navLabel = _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w300,
    height: 1,
    letterSpacing: 0.2,
  );

  static final wordmarkPrimary = _base.copyWith(
    fontSize: 23,
    fontWeight: FontWeight.w300,
    height: 0.9,
    letterSpacing: 0.5,
    color: GtsColors.accent,
  );

  static final wordmarkSecondary = _base.copyWith(
    fontSize: 16.5,
    fontWeight: FontWeight.w300,
    height: 0.9,
    color: GtsColors.grey600,
  );

  /// The dashboard panel's placeholder caption.
  static final panelCaption = _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 1,
    color: GtsColors.grey600,
  );

  static final footer = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: GtsColors.grey600,
  );

  // Compact (phone) scale: the desktop styles stepped down.
  static final heroKickerCompact = heroKicker.copyWith(fontSize: 21);
  static final heroTitleCompact = heroTitle.copyWith(fontSize: 28);
  static final sectionTitleCompact = sectionTitle.copyWith(fontSize: 24);
  static final bodyCompact = body.copyWith(fontSize: 17, height: 1.6);
  static final highlightCompact = highlight.copyWith(fontSize: 17);
  static final columnLabelCompact = columnLabel.copyWith(fontSize: 16);
  static final panelCaptionCompact = panelCaption.copyWith(fontSize: 20);

  /// Menu items in the compact navbar's panel.
  static final navLabelLarge = navLabel.copyWith(
    fontSize: 20,
    letterSpacing: 0.8,
  );
}

/// Motion: hover and press settle in 200 ms ease-out (as Citadel's), and
/// sections ease up into place the first time they scroll into view.
abstract final class GtsMotion {
  static const curve = Curves.easeOut;
  static const standard = Duration(milliseconds: 200);

  /// A section fading and rising into view.
  static const reveal = Duration(milliseconds: 700);
  static const revealCurve = Curves.easeOutCubic;
  static const revealOffset = 24.0;

  /// Section-to-section scrolling triggered from a control.
  static const scroll = Duration(milliseconds: 700);
}

/// Geometry of the 1280-wide desktop frame the layout is measured against.
abstract final class GtsLayout {
  static const designWidth = 1280.0;
  static const designHeight = 832.0;

  /// The hero is one viewport tall, but never shorter than this.
  static const minHeroHeight = 640.0;

  static const navBarHeight = 78.0;

  /// Content column for the left-aligned sections (x 65 … 1215).
  static const contentWidth = 1150.0;
  static const minGutter = 32.0;

  /// A column of the three-column sections: 391 apart, text inset 20.
  static const columnStride = 391.0;
  static const columnInset = 20.0;
  static const columnTextWidth = 328.0;

  static const controlHeight = 45.0;
  static const buttonWidth = 152.0;

  /// Email capture: field and its attached button.
  static const captureFieldWidth = 330.0;
  static const captureButtonWidth = 125.0;

  /// The dashboard panel: full-bleed, 1280 × 653 in the frame, top
  /// corners rounded.
  static const panelAspect = 1280 / 653;
  static const panelRadius = 50.0;
  static const panelMaxHeight = 760.0;

  /// Below this width the page takes its compact (phone and portrait
  /// tablet) layout.
  static const compactBreakpoint = 900.0;

  static bool isCompact(Size size) => size.width < compactBreakpoint;

  static const compactNavBarHeight = 64.0;
  static const compactGutter = 24.0;
  static const minCompactHeroHeight = 480.0;

  /// Touch controls on the compact layout are at least this tall.
  static const touchTarget = 48.0;
}
