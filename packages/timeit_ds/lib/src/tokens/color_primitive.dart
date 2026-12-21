import '_hex.dart';

/// Primitive colors — Figma `1 · Primitive / Color`.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
abstract final class TimeItColorPrimitive {
  // Phase
  static final standby = timeitHex('#009E73');
  static final work = timeitHex('#AF4D00');
  static final rest = timeitHex('#0072B2');
  static final complete = timeitHex('#111111');

  // Neutral
  static final white = timeitHex('#FFFFFF');
  static final black = timeitHex('#000000');
  static final cream = timeitHex('#F7F6F3');
  static final ink = timeitHex('#161618');
  static final inkSoft = timeitHex('#2A2A2E');
  static final lineLight = timeitHex('#D9D6CF');
  static final muteLight = timeitHex('#6B6B76');
  static final muteDark = timeitHex('#9A9AA3');
  static final fgDark = timeitHex('#F4F4F5');
  static final bgDark = timeitHex('#0B0B0C');
  static final surfaceDark = timeitHex('#161618');
  static final surfaceElevatedLight = timeitHex('#EFEDE8');
  static final surfaceElevatedDark = timeitHex('#1C1C1F');
  static final transparent = timeitHex('#FFFFFF00');

  // Accent / feedback
  static final accentPrimary = timeitHex('#AF4D00');
  /// Same vermilion for text links on cream (WCAG AA).
  static final accentLink = timeitHex('#AF4D00');
  static final error = timeitHex('#B00020');

  // Overlays
  static final pressOnAccent = timeitHex('#FFFFFF47');
  static final hoverOnAccent = timeitHex('#FFFFFF24');
  static final pressOnSurface = timeitHex('#AF4D0033');
  static final hoverOnSurface = timeitHex('#AF4D001A');
  /// Modal barrier behind sheets/dialogs — black @ 54% (`Colors.black54`).
  /// Figma `color/overlay/scrim`.
  static final scrim = timeitHex('#0000008A');
}
