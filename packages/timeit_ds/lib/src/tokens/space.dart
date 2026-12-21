/// Space tokens — Figma `1 · Primitive / Space` + `2 · Semantic / Space`.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06). Values in logical px.
abstract final class TimeItSpace {
  // Primitive scale
  static const double s0 = 0;
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 22;
  static const double s7 = 24;
  static const double s8 = 32;
  static const double s9 = 40;
  static const double s10 = 48;
  static const double s12 = 64;

  // Semantic
  static const double gapTight = s1;
  static const double gapDefault = s2;
  static const double gapSection = s8;
  static const double insetSm = s3;
  static const double insetMd = s4;
  static const double insetLg = s7;
  static const double insetScreen = s4;

  // Semantic control
  static const double controlTrack = s1;
  static const double controlHandle = s1;
  static const double controlSwitchHeight = s8;
  static const double controlWheelItem = s9;
}
