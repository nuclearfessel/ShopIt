/// Border width tokens — Figma Primitive / Semantic / Component Border.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
abstract final class TimeItBorder {
  // Primitive
  static const double width0 = 0;
  static const double width1 = 1;
  static const double width2 = 2;
  static const double width4 = 4;

  // Semantic
  static const double widthNone = width0;
  static const double widthDefault = width1;
  static const double widthStrong = width2;

  // Component
  static const double button = width1;
  static const double chip = width1;
  static const double card = width1;
  static const double field = width1;
  static const double iconButton = width0;
  static const double sheet = widthNone;
  static const double dialog = widthNone;
  static const double snackbar = widthNone;
  static const double dropdown = widthDefault;
  static const double onChrome = widthDefault;
  static const double progress = 3;
}
