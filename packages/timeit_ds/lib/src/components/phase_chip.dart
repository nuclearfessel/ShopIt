import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';
import 'phase.dart';

/// Phase Chip — Figma `Phase Chip` (filled phase) and `Phase Chip / Inactive`
/// (surface + phase border), matching the editor add-phase cue.
class TimeItPhaseChip extends StatelessWidget {
  const TimeItPhaseChip({
    super.key,
    required this.phase,
    this.label,
    this.onPressed,
    this.active = true,
  });

  final TimeItPhase phase;
  final String? label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final phaseColor = phase.color(colors);
    final text = label ?? phase.label;

    final Color bg;
    final Color fg;
    final BorderSide side;
    if (active) {
      bg = phaseColor;
      // Rest / work / standby: white labels (onAccent / onChrome).
      fg = phase == TimeItPhase.rest
          ? TimeItColorSemantic.onChrome
          : colors.onAccent;
      side = BorderSide.none;
    } else {
      bg = colors.surface;
      fg = colors.fg;
      side = BorderSide(color: phaseColor, width: TimeItBorder.chip);
    }

    final child = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: TimeItSize.chipPaddingX,
        vertical: TimeItSize.chipPaddingY,
      ),
      child: Text(
        text,
        softWrap: false,
        style: TimeItTypography.body.copyWith(
          fontWeight: TimeItTypography.weightSemibold,
          fontSize: 14,
          height: 1.2,
          color: fg,
        ),
      ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TimeItSize.chipRadius),
      side: side,
    );

    if (onPressed == null) {
      return Material(color: bg, shape: shape, child: child);
    }
    return Material(
      color: bg,
      shape: shape,
      child: InkWell(
        onTap: onPressed,
        customBorder: shape,
        child: child,
      ),
    );
  }
}
