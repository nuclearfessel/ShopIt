import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/icons.dart';
import '../tokens/radius.dart';
import '../tokens/typography.dart';
import 'card.dart';
import 'icon_button.dart';

enum TimeItStepperLayout { card, inline }

/// Integer stepper — Figma `Stepper` / shipped editor Rounds + Times controls.
///
/// − / + nudges; tap the value to open a picker ([onPick]). Value width is
/// locked to two Hepta digits so 9 → 10 does not resize the field.
class TimeItStepper extends StatelessWidget {
  const TimeItStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onNudge,
    required this.onPick,
    this.layout = TimeItStepperLayout.card,
    this.min = 1,
    this.max = 99,
  });

  final String label;
  final int value;
  final ValueChanged<int> onNudge;
  final VoidCallback onPick;
  final TimeItStepperLayout layout;
  final int min;
  final int max;

  static double twoDigitWidth(Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: '00',
        style: TimeItTypography.meta.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final fieldFill = Color.lerp(colors.bg, colors.surface, 0.22)!;
    final iconSize = layout == TimeItStepperLayout.card ? 22.0 : 20.0;
    final labelStyle = layout == TimeItStepperLayout.inline
        ? TimeItTypography.body.copyWith(
            fontSize: 14,
            fontWeight: TimeItTypography.weightMedium,
            color: colors.fg,
          )
        : TimeItTypography.body.copyWith(
            fontWeight: TimeItTypography.weightMedium,
            color: colors.fg,
          );

    final row = Row(
      children: [
        if (layout == TimeItStepperLayout.card) const SizedBox(width: 8),
        Expanded(child: Text(label, style: labelStyle)),
        DecoratedBox(
          decoration: BoxDecoration(
            color: fieldFill,
            borderRadius: TimeItRadius.control,
            border: Border.all(color: colors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TimeItIconButton(
                onPressed: value > min ? () => onNudge(value - 1) : null,
                tooltip: 'Decrease',
                compact: true,
                iconSize: iconSize,
                icon: TimeItIcons.remove,
                color: colors.fg,
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onPick,
                  borderRadius: TimeItRadius.control,
                  overlayColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return colors.accent.withValues(alpha: 0.20);
                    }
                    if (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused)) {
                      return colors.accent.withValues(alpha: 0.10);
                    }
                    return null;
                  }),
                  child: Padding(
                    padding: layout == TimeItStepperLayout.card
                        ? const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          )
                        : EdgeInsets.zero,
                    child: SizedBox(
                      width: twoDigitWidth(colors.fg),
                      child: Text(
                        '$value',
                        textAlign: TextAlign.center,
                        style: TimeItTypography.meta.copyWith(color: colors.fg),
                      ),
                    ),
                  ),
                ),
              ),
              TimeItIconButton(
                onPressed: value < max ? () => onNudge(value + 1) : null,
                tooltip: 'Increase',
                compact: true,
                iconSize: iconSize,
                icon: TimeItIcons.add,
                color: colors.fg,
              ),
            ],
          ),
        ),
      ],
    );

    if (layout == TimeItStepperLayout.inline) return row;

    return TimeItCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: row,
    );
  }
}
