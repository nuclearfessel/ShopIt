import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';
import 'overlays.dart';

enum TimeItButtonVariant { filled, outlined, text }

/// Button — Figma `Button / Filled` · `Outlined` · `Text`.
///
/// Default padding matches the shipped app primary CTAs (22×14). Use
/// [compact] for app-bar actions so they match Material [TextButton] density.
class TimeItButton extends StatelessWidget {
  const TimeItButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TimeItButtonVariant.filled,
    this.icon,
    this.expanded = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final TimeItButtonVariant variant;
  final Widget? icon;
  final bool expanded;

  /// App-bar / dialog action density (no 22×14 CTA padding).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final padding = compact
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
        : EdgeInsets.symmetric(
            horizontal: TimeItSize.buttonPaddingX,
            vertical: TimeItSize.buttonPaddingY,
          );
    final minSize = compact ? const Size(0, 40) : const Size(0, 48);
    final shape = RoundedRectangleBorder(
      borderRadius: TimeItRadius.control,
    );
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon!,
              SizedBox(width: TimeItSize.buttonGap),
              Text(label),
            ],
          );

    final Widget button = switch (variant) {
      TimeItButtonVariant.filled => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: colors.onAccent,
            disabledBackgroundColor: colors.accent.withValues(alpha: 0.4),
            disabledForegroundColor: colors.onAccent.withValues(alpha: 0.7),
            padding: padding,
            minimumSize: minSize,
            shape: shape,
            textStyle: TimeItTypography.button,
          ).copyWith(overlayColor: TimeItOverlays.forAccent(colors)),
          child: child,
        ),
      TimeItButtonVariant.outlined => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.fg,
            disabledForegroundColor: colors.mute,
            side: BorderSide(color: colors.line, width: TimeItBorder.button),
            padding: padding,
            minimumSize: minSize,
            shape: shape,
            textStyle: TimeItTypography.button,
          ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
          child: child,
        ),
      TimeItButtonVariant.text => TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: colors.fg,
            disabledForegroundColor: colors.mute,
            padding: padding,
            minimumSize: minSize,
            shape: shape,
            textStyle: compact
                ? TimeItTypography.button.copyWith(
                    fontWeight: TimeItTypography.weightMedium,
                  )
                : TimeItTypography.button.copyWith(
                    fontWeight: TimeItTypography.weightMedium,
                  ),
          ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
          child: child,
        ),
    };

    if (!expanded) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
