import 'package:flutter/material.dart';

import 'color_primitive.dart';

/// Elevation effect styles — Figma Foundations `Elevation/Soft` + `Elevation/Press`.
/// There is no “None” token (flat UI = omit elevation). Source: 2026-12-06 Bridge.
abstract final class TimeItEffects {
  /// Soft drop shadow (optional lift — not used as default chrome in the app).
  static final soft = [
    BoxShadow(
      color: TimeItColorPrimitive.ink.withValues(alpha: 0.12),
      offset: const Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  /// Press cue — accent-tinted (prefer overlay fills via [TimeItColorSemantic]).
  static final press = [
    BoxShadow(
      color: TimeItColorPrimitive.accentPrimary.withValues(alpha: 0.2),
      offset: Offset.zero,
      blurRadius: 0,
      spreadRadius: 0,
    ),
  ];
}
