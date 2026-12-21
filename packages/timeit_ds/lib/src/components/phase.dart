import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';

/// Workout phase — matches Figma Phase Chip / Phase Band variants.
enum TimeItPhase {
  standby,
  work,
  rest,
}

extension TimeItPhaseX on TimeItPhase {
  String get label => switch (this) {
        TimeItPhase.standby => 'Standby',
        TimeItPhase.work => 'Work',
        TimeItPhase.rest => 'Rest',
      };

  Color color(TimeItColorSemantic colors) => switch (this) {
        TimeItPhase.standby => colors.phaseStandby,
        TimeItPhase.work => colors.phaseWork,
        TimeItPhase.rest => colors.phaseRest,
      };
}
