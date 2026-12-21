import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';

/// Slider — Figma `Slider` / shipped Settings [_BeepCountSlider].
class TimeItSlider extends StatelessWidget {
  const TimeItSlider({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final int? divisions;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    final titleColor = enabled ? colors.listRowTitle : colors.listRowSubtitle;
    final intValue = value.round();

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TimeItTypography.body.copyWith(color: titleColor),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TimeItTypography.subtitle
                            .copyWith(color: colors.listRowSubtitle),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                '$intValue',
                style: TimeItTypography.value.copyWith(color: titleColor),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: TimeItSize.sliderTrackHeight,
              activeTrackColor: colors.sliderActive,
              inactiveTrackColor: colors.sliderInactive,
              thumbColor: colors.sliderThumb,
              overlayColor: colors.sliderActive.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions ?? (max - min).round(),
              label: '$intValue',
              onChanged: enabled ? onChanged : null,
            ),
          ),
        ],
      ),
    );
  }
}
