import 'package:flutter/material.dart';

/// Radius tokens — Figma `1 · Primitive / Radius`.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
abstract final class TimeItRadius {
  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 18;
  static const double full = 999;

  /// Semantic `radius/control` → primitive md.
  static const double controlToken = md;

  /// Default control radius (md) — matches shipped app corner.
  static BorderRadius get control => BorderRadius.circular(controlToken);

  static BorderRadius circular(double r) => BorderRadius.circular(r);
}
