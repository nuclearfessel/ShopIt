import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';
import 'phase.dart';

/// Phase Band — Figma `Phase Band` (Work / Standby / Rest).
/// Full-bleed phase color with label + optional time; min height from tokens.
class TimeItPhaseBand extends StatelessWidget {
  const TimeItPhaseBand({
    super.key,
    required this.phase,
    this.timeText,
    this.label,
    this.child,
    this.expand = true,
  });

  final TimeItPhase phase;
  final String? timeText;
  final String? label;
  final Widget? child;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final bg = phase.color(colors);
    // Digits: white (large-type AA). Small labels: white onAccent on phase fills.
    final onDigits = TimeItColorSemantic.onChrome;
    final onLabel = phase == TimeItPhase.rest
        ? TimeItColorSemantic.onChrome
        : colors.onAccent;

    final content = Padding(
      padding: const EdgeInsets.all(TimeItSize.cardPadding),
      child: child ??
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                (label ?? phase.label).toUpperCase(),
                style: TimeItTypography.phaseLabelTight.copyWith(
                  letterSpacing: 1.2,
                  color: onLabel,
                ),
              ),
              if (timeText != null) ...[
                const SizedBox(height: 4),
                Text(
                  timeText!,
                  style: TimeItTypography.digitsSm.copyWith(
                    color: onDigits,
                    fontSize: 40,
                  ),
                ),
              ],
            ],
          ),
    );

    final box = ColoredBox(
      color: bg,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: TimeItSize.phaseBandMinHeight),
        child: content,
      ),
    );

    if (!expand) return box;
    return SizedBox.expand(child: box);
  }
}
