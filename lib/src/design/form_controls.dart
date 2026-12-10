import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// A square-cornered text field: grey outline at rest, red when focused or
/// in error, the label as its placeholder.
class SiteTextField extends StatefulWidget {
  const SiteTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.focusNode,
    this.error = false,
    this.maxLines = 1,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.onSubmitted,
    this.height = GtsLayout.controlHeight,
    this.strokeColor,
    this.maxLength,
  });

  final TextEditingController controller;
  final String hint;
  final FocusNode? focusNode;
  final bool error;
  final int maxLines;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Height of a single-line field.
  final double height;

  /// The resting outline; defaults to grey.
  final Color? strokeColor;
  final int? maxLength;

  @override
  State<SiteTextField> createState() => _SiteTextFieldState();
}

class _SiteTextFieldState extends State<SiteTextField> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() => _focused = _focus.hasFocus);

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.strokeColor ?? GtsColors.fieldStroke;
    final stroke = widget.error || _focused
        ? GtsColors.accent
        : _hovered
        ? GtsColors.grey600
        : rest;
    final multiline = widget.maxLines > 1;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: GtsMotion.standard,
        curve: GtsMotion.curve,
        height: multiline ? null : widget.height,
        alignment: multiline ? Alignment.topLeft : Alignment.centerLeft,
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: multiline ? 10 : 0,
        ),
        decoration: BoxDecoration(
          color: GtsColors.paper,
          border: Border.all(color: stroke),
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          maxLines: widget.maxLines,
          minLines: multiline ? widget.maxLines : 1,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          inputFormatters: [
            if (widget.maxLength != null)
              LengthLimitingTextInputFormatter(widget.maxLength),
          ],
          style: GtsType.field,
          cursorColor: GtsColors.accent,
          decoration: InputDecoration.collapsed(
            hintText: widget.hint,
            hintStyle: GtsType.fieldHint,
          ),
        ),
      ),
    );
  }
}

/// One-of-several choice chips — the contact form's plan picker.
class ChoiceChips extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// id → label.
  final Map<String, String> options;
  final String? selected;

  /// Tapping the selected chip clears the choice.
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final MapEntry(key: id, value: label) in options.entries)
        _Chip(
          label: label,
          selected: id == selected,
          onTap: () => onSelected(id == selected ? null : id),
        ),
    ],
  );
}

class _Chip extends StatefulWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        selected: on,
        label: widget.label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: GtsMotion.standard,
            curve: GtsMotion.curve,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: on
                  ? GtsColors.accent
                  : _hovered
                  ? GtsColors.accent.withValues(alpha: 0.07)
                  : GtsColors.paper,
              border: Border.all(
                color: on || _hovered
                    ? GtsColors.accent
                    : GtsColors.fieldStroke,
              ),
            ),
            child: Text(
              widget.label,
              style: GtsType.field.copyWith(
                fontSize: 16,
                color: on ? GtsColors.paper : GtsColors.grey700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
