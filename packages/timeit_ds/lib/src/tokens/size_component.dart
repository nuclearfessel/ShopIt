import 'typography.dart';

/// Component size tokens — Figma `3 · Component / Size`.
/// Source: Foundations `jr4P6fM9lFaP3hBpxiA2sL` (2026-12-06).
abstract final class TimeItSize {
  static const double buttonPaddingX = 22;
  static const double buttonPaddingY = 14;
  static const double buttonRadius = 8;
  static const double buttonGap = 8;

  static const double chipPaddingX = 12;
  static const double chipPaddingY = 8;
  static const double chipRadius = 8;

  static const double cardPadding = 16;
  static const double cardRadius = 8;

  static const double fieldPaddingX = 12;
  static const double fieldPaddingY = 12;
  static const double fieldHeight = 44;
  static const double fieldRadius = 8;

  static const double icon = 24;
  static const double iconNav = 20;
  static const double iconButton =
      40; // owner 2026-12-09; Figma still 44 — update variable

  static const double appBarHeight = 56;
  static const double fabPaddingX = 22;
  static const double fabGap = 10;
  static const double phaseBandMinHeight = 120;

  static const double switchWidth = 52;
  static const double switchHeight = 32;

  static const double linkPaddingX = 4;
  static const double linkPaddingY = 8;

  // On Chrome / list / slider / progress
  static const double onChromeHeight = 56; // portrait primary
  static const double onChromeHeightWide = 64; // landscape / horizontal strip
  static const double onChromeSecondaryHeight = 48; // portrait Reset/Skip
  static const double onChromeGap = 8;
  static const double onChromeGapWide = 10;
  static const double listRowMinHeight = 56;
  static const double sliderTrackHeight = 4; // space/control/track → space/1
  static const double progressLinearHeight = 4;
  static const double progressRunHeight = 8; // run-screen phase progress
  static const double progressCircularSize = 36;
  static const double appBarMark = 28;

  // Sheet
  static const double sheetPaddingX = 16; // inset/screen
  static const double sheetPaddingY = 16; // inset/md
  static const double sheetRadius = 16;
  static const double sheetGap = 8; // gap/default
  static const double sheetWheelHeight = 160;
  static const double sheetWheelItem = 40; // space/control/wheel-item → space/9
  static const double sheetHandleWidth = 36;
  static const double sheetHandleHeight = 4; // space/control/handle → space/1
  static const double sheetOptionPaddingY = 14;

  // Dialog / snackbar / empty / phase row
  static const double dialogPadding = 24; // inset/lg
  static const double dialogRadius = 8; // radius/control → md
  static const double snackbarRadius = 8;
  static const double snackbarPaddingX = 16; // inset/md
  static const double snackbarPaddingY = 14;
  static const double emptyGap = 16; // inset/md
  /// Brand mark on empty state — portrait / landscape (matches shipped Home).
  static const double emptyMark = 112;
  static const double emptyMarkLandscape = 72;
  static const double emptyPadX = 28;
  static const double emptyPadXLandscape = 36;
  static const double emptyPadY = 28;
  static const double emptyPadYLandscape = 12;
  static const double emptyHeadline = 26;
  static const double emptyHeadlineLandscape = 22;
  static const double emptyBody = 14;
  static const double emptyBodyLandscape = 13.5;
  static const double phaseRowPaddingX = 12; // inset/sm
  static const double phaseRowPaddingY = 10;
  static const double phaseRowDot = 12; // inset/sm

  /// Closed dropdown value — matches the open menu (`font/size/md`).
  static const double dropdownLabelSize = TimeItTypography.sizeMd;

  /// Menu row height — 40px, with rows sitting flush against each other.
  static const double menuItemHeight = 40;
  static const double menuItemPaddingX = 16;
  static const double menuItemPaddingY = 0;
  static const double menuPaddingY = 0;
  static const double menuItemGap = 0;
  static const double menuMaxHeight = 320;
  static const double menuRadius = 8;
}
