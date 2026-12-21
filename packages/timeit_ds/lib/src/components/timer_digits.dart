import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/typography.dart';

/// Timer Digits — Figma `Timer Digits` (Hepta Slab tabular).
class TimeItTimerDigits extends StatelessWidget {
  const TimeItTimerDigits({
    super.key,
    required this.text,
    this.color,
    this.compact = false,
    this.fontSize,
  });

  final String text;
  final Color? color;
  final bool compact;
  /// Overrides display / display-sm when the run layout scales digits.
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final style = (compact ? TimeItTypography.digitsSm : TimeItTypography.digits)
        .copyWith(
      color: color ?? colors.fg,
      fontSize: fontSize,
    );
    return Text(
      text,
      style: style,
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
    );
  }
}
