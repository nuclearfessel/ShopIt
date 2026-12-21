import 'package:flutter/material.dart';

/// Typography tokens — Figma `1 · Primitive / Typography` + Metrics.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
///
/// Family names are package-qualified (`packages/timeit_ds/…`) so host apps
/// and the gallery resolve the fonts declared in this package’s pubspec.
/// (Bare `HeptaSlab` only works when the host re-registers the same family.)
///
/// Line heights sit above the Figma 1.0 / 1.35 values so headers, titles,
/// body, and captions keep vertical room on every TimeIt surface.
abstract final class TimeItTypography {
  static const String package = 'timeit_ds';

  /// Asset family id in this package’s pubspec (without package prefix).
  static const String familyDisplayId = 'HeptaSlab';
  static const String familyBodyId = 'PlusJakartaSans';

  /// Resolved [TextStyle.fontFamily] for Hepta Slab (digits + headers).
  /// Must match FontManifest keys from this package’s pubspec fonts.
  static const String familyDisplay = 'packages/timeit_ds/HeptaSlab';

  /// Resolved [TextStyle.fontFamily] for Plus Jakarta Sans (UI copy).
  static const String familyBody = 'packages/timeit_ds/PlusJakartaSans';

  // Primitive sizes — Figma `font/size/*`
  static const double sizeXs = 12;
  static const double sizeNav = 12;
  static const double sizeSm = 13;
  static const double sizeMd = 15;
  static const double sizeLg = 17;
  static const double sizeXl = 22;
  static const double size2xl = 28;
  static const double sizeDisplay = 72;
  static const double sizeDisplaySm = 48;

  // Letter — Figma `font/letter/*`
  static const double letterTight = -2;
  static const double letterButton = 0.1;

  // Weight — Figma `font/weight/*`
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemibold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;

  // Line — Figma `font/line/*` plus Shopped/host rhythm.
  static const double lineDigits = 72;
  static const double lineDigitsSm = 48;
  static const double lineTight = 1;
  static const double lineHeader = 1.28;
  static const double lineTitle = 1.32;
  static const double lineButton = 1.25;
  static const double lineBody = 1.5;
  static const double lineBodyLoose = 1.55;
  static const double lineCaption = 1.45;

  // ── Composed styles (use these; don’t rebuild from ad-hoc sizes) ──────────

  static const TextStyle digits = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeDisplay,
    height: lineTight,
    letterSpacing: letterTight,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle digitsSm = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeDisplaySm,
    height: lineTight,
    letterSpacing: letterTight,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// App bar / screen headers — Hepta xl.
  static const TextStyle header = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeXl,
    height: lineHeader,
  );

  /// Card / section titles — Hepta lg+1 (18, matches Home timer cards).
  static const TextStyle title = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 18,
    height: lineTitle,
  );

  /// Settings section label — Hepta 18.
  static const TextStyle section = title;

  /// Duration / numeric meta on rows — Hepta 16.
  static const TextStyle meta = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 16,
    height: lineTitle,
  );

  /// Slider value readout — Hepta 20.
  static const TextStyle value = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 20,
    height: lineTitle,
  );

  /// Filled / outlined button label — Jakarta bold md.
  static const TextStyle button = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: sizeMd,
    height: lineButton,
    letterSpacing: letterButton,
  );

  /// Default UI copy — Jakarta medium md.
  static const TextStyle body = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeMd,
    height: lineBody,
  );

  /// Closed dropdown value — same body size as the open menu.
  static const TextStyle dropdown = body;

  /// Open-menu item label — same 15px size, tight line so glyphs sit in the row center.
  static const TextStyle dropdownMenu = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeMd,
    height: lineTight,
  );

  /// Secondary / mute lines — Jakarta medium sm.
  static const TextStyle subtitle = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeSm,
    height: lineCaption,
  );

  /// Navigation rail and bottom-bar labels — Jakarta medium xs.
  static const TextStyle nav = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: sizeNav,
    height: lineCaption,
  );

  /// Sheet option title — Jakarta semibold 16.
  static const TextStyle sheetTitle = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightSemibold,
    fontSize: 16,
    height: lineTitle,
  );

  /// Empty-state headline portrait — Hepta 26.
  static const TextStyle emptyHeadline = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: 26,
    height: lineHeader,
  );

  /// Empty-state headline landscape — Hepta 22 (xl).
  static const TextStyle emptyHeadlineLandscape = TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: sizeXl,
    height: lineHeader,
  );

  /// Empty-state body portrait.
  static const TextStyle emptyBody = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 14,
    height: lineBodyLoose,
  );

  /// Empty-state body landscape.
  static const TextStyle emptyBodyLandscape = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 13.5,
    height: lineBodyLoose,
  );

  /// Run chrome phase label (WORK / REST).
  static const TextStyle phaseLabel = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 18,
    letterSpacing: 2,
    height: lineTight,
  );

  /// Run chrome phase label when the pane is tight.
  static const TextStyle phaseLabelTight = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 14,
    letterSpacing: 2,
    height: lineTight,
  );

  /// On-chrome primary control (Start / Pause) — Hepta.
  static TextStyle onChromePrimary({required double height}) => TextStyle(
    fontFamily: familyDisplay,
    fontWeight: weightSemibold,
    fontSize: height >= 64 ? 20 : 18,
    height: lineHeader,
  );

  /// On-chrome secondary control (Reset / Skip) — Jakarta bold.
  static const TextStyle onChromeSecondary = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightBold,
    fontSize: 16,
    letterSpacing: 0.2,
    height: lineButton,
  );

  /// Run chrome step summary / up-next — Jakarta medium 14.
  static const TextStyle runMeta = TextStyle(
    fontFamily: familyBody,
    fontWeight: weightMedium,
    fontSize: 14,
    height: lineCaption,
  );
}
