import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_component.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';

enum TimeItProgressType { linear, circular }

/// Progress — Figma `Progress` + shipped Home / Run usage.
///
/// Home loading uses circular accent. Run phase bar uses [onChrome] track
/// at [TimeItSize.progressRunHeight].
class TimeItProgress extends StatelessWidget {
  const TimeItProgress({
    super.key,
    this.type = TimeItProgressType.linear,
    this.value,
    this.onChrome = false,
  });

  final TimeItProgressType type;

  /// `null` = indeterminate.
  final double? value;

  /// Run-screen phase bar: white indicator on translucent white track.
  final bool onChrome;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    final chrome = TimeItColorSemantic.onChrome;

    if (onChrome && type == TimeItProgressType.linear) {
      return ClipRRect(
        borderRadius: TimeItRadius.control,
        child: LinearProgressIndicator(
          value: value,
          minHeight: TimeItSize.progressRunHeight,
          backgroundColor: chrome.withValues(alpha: 0.2),
          color: chrome,
        ),
      );
    }

    return switch (type) {
      TimeItProgressType.linear => ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: TimeItSize.progressLinearHeight,
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: colors.progressTrack,
              color: colors.progressIndicator,
              minHeight: TimeItSize.progressLinearHeight,
            ),
          ),
        ),
      TimeItProgressType.circular => SizedBox(
          width: TimeItSize.progressCircularSize,
          height: TimeItSize.progressCircularSize,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: TimeItBorder.progress,
            color: colors.progressIndicator,
          ),
        ),
    };
  }
}
