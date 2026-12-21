import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';

/// Press / hover / focus overlays — Foundations semantic overlay tokens.
abstract final class TimeItOverlays {
  static WidgetStateProperty<Color?> forAccent(TimeItColorSemantic colors) {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) return colors.pressOnAccent;
      if (states.contains(WidgetState.hovered)) return colors.hoverOnAccent;
      if (states.contains(WidgetState.focused)) return colors.hoverOnAccent;
      return null;
    });
  }

  static WidgetStateProperty<Color?> forSurface(TimeItColorSemantic colors) {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) return colors.pressOnSurface;
      if (states.contains(WidgetState.hovered)) return colors.hoverOnSurface;
      if (states.contains(WidgetState.focused)) return colors.hoverOnSurface;
      return null;
    });
  }
}
