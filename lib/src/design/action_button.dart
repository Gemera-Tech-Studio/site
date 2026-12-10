import 'package:flutter/material.dart';

import 'tokens.dart';

enum ActionButtonStyle {
  /// Red fill, paper label — "See plans", "Get started".
  filled,

  /// 1 px red outline, red label — "Get in touch", "See pricing".
  outlined,
}

/// The square-cornered call-to-action button used across the site.
///
/// Figma defines only the resting look. Hover and press use Citadel's
/// motion (200 ms ease-out): the filled button deepens, the outlined one
/// takes a faint red wash, and a press settles a little further.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.style,
    this.width = GtsLayout.buttonWidth,
    this.height = GtsLayout.controlHeight,
    this.busy = false,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final ActionButtonStyle style;
  final double? width;
  final double height;

  /// Shows a small spinner in place of the label.
  final bool busy;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _hovered = false;
  bool _pressed = false;

  static final _accentDeep = Color.lerp(GtsColors.accent, Colors.black, 0.14)!;
  static final _accentSink = Color.lerp(GtsColors.accent, Colors.black, 0.26)!;

  bool get _enabled => widget.onPressed != null && !widget.busy;

  Color get _fill {
    final filled = widget.style == ActionButtonStyle.filled;
    if (_pressed) {
      return filled ? _accentSink : GtsColors.accent.withValues(alpha: 0.14);
    }
    if (_hovered && _enabled) {
      return filled ? _accentDeep : GtsColors.accent.withValues(alpha: 0.07);
    }
    return filled ? GtsColors.accent : GtsColors.accent.withValues(alpha: 0);
  }

  void _activate() {
    if (_enabled) widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final filled = widget.style == ActionButtonStyle.filled;
    final ink = filled ? GtsColors.paper : GtsColors.accent;
    return FocusableActionDetector(
      enabled: _enabled,
      onShowFocusHighlight: (v) => setState(() => _hovered = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _activate();
            return null;
          },
        ),
      },
      child: MouseRegion(
        cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Semantics(
          button: true,
          enabled: _enabled,
          label: widget.label,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            onTap: _enabled ? _activate : null,
            child: AnimatedContainer(
              duration: GtsMotion.standard,
              curve: GtsMotion.curve,
              width: widget.width,
              height: widget.height,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _fill,
                border: Border.all(
                  color: filled && _hovered ? _accentDeep : GtsColors.accent,
                  width: 1,
                ),
              ),
              child: widget.busy
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: ink,
                      ),
                    )
                  : Text(
                      widget.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: GtsType.control.copyWith(color: ink),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
