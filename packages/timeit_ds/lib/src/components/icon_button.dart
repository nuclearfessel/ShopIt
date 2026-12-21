import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import 'overlays.dart';

/// Icon Button — Figma `Icon Button`.
///
/// The container is always [TimeItSize.iconButton] × [TimeItSize.iconButton]
/// (40×40); the glyph is centred inside it. The container *is* the touch
/// target — it is never padded out to 48 by the theme.
class TimeItIconButton extends StatelessWidget {
  const TimeItIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.iconSize,
    this.fill,
    this.weight,
    this.compact = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  /// Override foreground (e.g. on phase-colored run chrome).
  final Color? color;

  /// Override glyph size; default [TimeItSize.icon].
  final double? iconSize;

  /// Material Symbols FILL axis (0 outline, 1 solid). Null keeps the theme
  /// default (0). Settings uses 1.
  final double? fill;

  /// Material Symbols weight axis (100–700). Null keeps the theme default
  /// (300). The More (⋯) icon uses 700.
  final double? weight;

  /// Kept for call-site compatibility. Size is fixed at 40×40 either way.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final fg = color ?? colors.fg;
    const box = Size(TimeItSize.iconButton, TimeItSize.iconButton);
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.standard,
      icon: Icon(
        icon,
        size: iconSize ?? TimeItSize.icon,
        fill: fill,
        weight: weight,
      ),
      style: IconButton.styleFrom(
        foregroundColor: fg,
        disabledForegroundColor: colors.mute,
        minimumSize: box,
        maximumSize: box,
        fixedSize: box,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: TimeItRadius.control),
      ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
    );
  }
}
