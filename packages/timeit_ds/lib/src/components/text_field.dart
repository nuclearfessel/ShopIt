import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';

/// Text Field — matches TimeIt app fields (floating [label], bordered input).
///
/// Visual contract is the shipped app: Material floating label inside the
/// outline, not a separate caption above the control.
class TimeItTextField extends StatelessWidget {
  const TimeItTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.style,
    this.fillColor,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final bool autofocus;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextStyle? style;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final radius = TimeItRadius.control;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onTap: onTap,
      enabled: enabled,
      autofocus: autofocus,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      style: style ?? TimeItTypography.body.copyWith(color: colors.fg),
      cursorColor: colors.accent,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        hintStyle: TimeItTypography.body.copyWith(color: colors.mute),
        filled: fillColor != null,
        fillColor: fillColor,
        contentPadding: EdgeInsets.symmetric(
          horizontal: TimeItSize.fieldPaddingX,
          vertical: TimeItSize.fieldPaddingY,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.line, width: TimeItBorder.field),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.line, width: TimeItBorder.field),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide:
              BorderSide(color: colors.accent, width: TimeItBorder.widthStrong),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: colors.line.withValues(alpha: 0.5),
            width: TimeItBorder.field,
          ),
        ),
      ),
    );
  }
}
