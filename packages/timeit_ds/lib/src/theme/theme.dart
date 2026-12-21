import 'package:flutter/material.dart';

import '../components/overlays.dart';
import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/space.dart';
import '../tokens/typography.dart';

/// Token-backed [ThemeData] for TimeIt surfaces (gallery, previews, host apps).
///
/// Every Material role is filled from Foundations semantic / size / typography
/// tokens — no Material default typefaces or ad-hoc hex.
abstract final class TimeItTheme {
  static ThemeData light() => of(Brightness.light);
  static ThemeData dark() => of(Brightness.dark);

  /// Material [TextTheme] mapped onto TimeIt typography tokens.
  static TextTheme textTheme(Color fg) {
    TextStyle body(TextStyle base) => base.copyWith(color: fg);
    return TextTheme(
      displayLarge: body(TimeItTypography.digits),
      displayMedium: body(TimeItTypography.digitsSm),
      displaySmall: body(TimeItTypography.emptyHeadline),
      headlineLarge: body(TimeItTypography.header),
      headlineMedium: body(TimeItTypography.title),
      headlineSmall: body(TimeItTypography.meta),
      titleLarge: body(TimeItTypography.header),
      titleMedium: body(TimeItTypography.title),
      titleSmall: body(TimeItTypography.sheetTitle),
      bodyLarge: body(
        TimeItTypography.body.copyWith(fontSize: TimeItTypography.sizeLg),
      ),
      bodyMedium: body(TimeItTypography.body),
      bodySmall: body(TimeItTypography.subtitle),
      labelLarge: body(TimeItTypography.button),
      labelMedium: body(TimeItTypography.body),
      labelSmall: body(
        TimeItTypography.subtitle.copyWith(fontSize: TimeItTypography.sizeXs),
      ),
    );
  }

  static ThemeData of(Brightness brightness) {
    final colors = TimeItColorSemantic.of(brightness);
    final shape = RoundedRectangleBorder(borderRadius: TimeItRadius.control);
    final theme = textTheme(colors.fg);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: TimeItTypography.familyBody,
      scaffoldBackgroundColor: colors.bg,
      splashFactory: InkRipple.splashFactory,
      splashColor: colors.pressOnSurface,
      highlightColor: colors.hoverOnSurface,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        secondary: colors.accent,
        onSecondary: colors.onAccent,
        error: colors.error,
        onError: colors.onAccent,
        surface: colors.surface,
        onSurface: colors.fg,
        outline: colors.line,
        scrim: colors.scrim,
      ),
      textTheme: theme,
      primaryTextTheme: textTheme(colors.onAccent),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bg,
        foregroundColor: colors.fg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TimeItTypography.header.copyWith(color: colors.fg),
        toolbarTextStyle: TimeItTypography.body.copyWith(color: colors.fg),
        iconTheme: IconThemeData(
          color: colors.fg,
          size: TimeItSize.icon,
          weight: 300,
        ),
        actionsIconTheme: IconThemeData(
          color: colors.fg,
          size: TimeItSize.icon,
          weight: 300,
        ),
      ),
      iconTheme: IconThemeData(
        color: colors.fg,
        size: TimeItSize.icon,
        weight: 300,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(
          side: BorderSide(color: colors.line, width: TimeItBorder.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TimeItSize.dialogRadius),
        ),
        titleTextStyle: TimeItTypography.header.copyWith(color: colors.fg),
        contentTextStyle: TimeItTypography.body.copyWith(
          fontSize: 14,
          color: colors.fg,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        splashColor: colors.pressOnAccent,
        focusColor: colors.hoverOnAccent,
        hoverColor: colors.hoverOnAccent,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: shape,
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: TimeItSize.fabPaddingX,
        ),
        extendedIconLabelSpacing: TimeItSize.fabGap,
        extendedTextStyle: TimeItTypography.button,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.accent.withValues(alpha: 0.4),
          disabledForegroundColor: colors.onAccent.withValues(alpha: 0.7),
          padding: const EdgeInsets.symmetric(
            horizontal: TimeItSize.buttonPaddingX,
            vertical: TimeItSize.buttonPaddingY,
          ),
          minimumSize: const Size(0, 48),
          shape: shape,
          textStyle: TimeItTypography.button,
        ).copyWith(overlayColor: TimeItOverlays.forAccent(colors)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.fg,
          disabledForegroundColor: colors.mute,
          side: BorderSide(color: colors.line, width: TimeItBorder.button),
          padding: const EdgeInsets.symmetric(
            horizontal: TimeItSize.buttonPaddingX,
            vertical: TimeItSize.buttonPaddingY,
          ),
          minimumSize: const Size(0, 48),
          shape: shape,
          textStyle: TimeItTypography.button,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.fg,
          disabledForegroundColor: colors.mute,
          textStyle: TimeItTypography.body,
          shape: shape,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.fg,
          disabledForegroundColor: colors.mute,
          minimumSize: const Size(TimeItSize.iconButton, TimeItSize.iconButton),
          shape: shape,
        ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          elevation: 0,
          shape: shape,
          textStyle: TimeItTypography.button,
        ).copyWith(overlayColor: TimeItOverlays.forAccent(colors)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: const WidgetStatePropertyAll(TimeItTypography.subtitle),
          side: WidgetStatePropertyAll(
            BorderSide(color: colors.line, width: TimeItBorder.button),
          ),
          shape: WidgetStatePropertyAll(shape),
          overlayColor: TimeItOverlays.forSurface(colors),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        disabledColor: colors.surfaceElevated,
        selectedColor: colors.accent,
        secondarySelectedColor: colors.accent,
        labelStyle: TimeItTypography.body.copyWith(color: colors.fg),
        secondaryLabelStyle: TimeItTypography.body.copyWith(
          color: colors.onAccent,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: TimeItSize.chipPaddingX,
          vertical: TimeItSize.chipPaddingY,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TimeItSize.chipRadius),
          side: BorderSide(color: colors.line, width: TimeItBorder.chip),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: TimeItBorder.widthDefault,
        space: TimeItBorder.widthDefault,
      ),
      dividerColor: colors.line,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surface,
        contentTextStyle: TimeItTypography.body.copyWith(color: colors.fg),
        actionTextColor: colors.accent,
        behavior: SnackBarBehavior.fixed,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBarrierColor: colors.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TimeItSize.sheetRadius),
          ),
        ),
        dragHandleColor: colors.line,
        dragHandleSize: const Size(
          TimeItSize.sheetHandleWidth,
          TimeItSize.sheetHandleHeight,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.fg,
        textColor: colors.fg,
        selectedColor: colors.accent,
        contentPadding: EdgeInsets.zero,
        minVerticalPadding: TimeItSpace.s2,
        titleTextStyle: TimeItTypography.body.copyWith(color: colors.fg),
        subtitleTextStyle: TimeItTypography.subtitle.copyWith(
          color: colors.mute,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.accent,
        inactiveTrackColor: colors.line,
        thumbColor: colors.accent,
        overlayColor: colors.accent.withValues(alpha: 0.12),
        trackHeight: TimeItSize.sliderTrackHeight,
        valueIndicatorTextStyle: TimeItTypography.subtitle.copyWith(
          color: colors.onAccent,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: TimeItSize.fieldPaddingX,
          vertical: TimeItSize.fieldPaddingY,
        ),
        border: OutlineInputBorder(
          borderRadius: TimeItRadius.control,
          borderSide: BorderSide(color: colors.line, width: TimeItBorder.field),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: TimeItRadius.control,
          borderSide: BorderSide(color: colors.line, width: TimeItBorder.field),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: TimeItRadius.control,
          borderSide: BorderSide(
            color: colors.accent,
            width: TimeItBorder.widthStrong,
          ),
        ),
        labelStyle: TimeItTypography.body.copyWith(color: colors.mute),
        hintStyle: TimeItTypography.body.copyWith(color: colors.mute),
        floatingLabelStyle: TimeItTypography.body.copyWith(
          color: colors.accent,
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TimeItTypography.dropdown.copyWith(color: colors.fg),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: TimeItRadius.control),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: TimeItSize.fieldPaddingX,
            vertical: 10,
          ),
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: TimeItSize.menuPaddingY),
          ),
          maximumSize: const WidgetStatePropertyAll(
            Size(double.infinity, TimeItSize.menuMaxHeight),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TimeItSize.menuRadius),
              side: BorderSide(
                color: colors.line,
                width: TimeItBorder.dropdown,
              ),
            ),
          ),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: TimeItSize.menuPaddingY),
          ),
          maximumSize: const WidgetStatePropertyAll(
            Size(double.infinity, TimeItSize.menuMaxHeight),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TimeItSize.menuRadius),
              side: BorderSide(
                color: colors.line,
                width: TimeItBorder.dropdown,
              ),
            ),
          ),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(0, TimeItSize.menuItemHeight),
          ),
          maximumSize: const WidgetStatePropertyAll(
            Size(double.infinity, TimeItSize.menuItemHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: TimeItSize.menuItemPaddingX,
              vertical: TimeItSize.menuItemPaddingY,
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            TimeItTypography.dropdownMenu.copyWith(color: colors.fg),
          ),
          foregroundColor: WidgetStatePropertyAll(colors.fg),
          alignment: Alignment.centerLeft,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        textStyle: TimeItTypography.dropdownMenu.copyWith(color: colors.fg),
        menuPadding: const EdgeInsets.symmetric(
          vertical: TimeItSize.menuPaddingY,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TimeItSize.menuRadius),
          side: BorderSide(color: colors.line, width: TimeItBorder.dropdown),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        linearTrackColor: colors.line,
        circularTrackColor: colors.line,
        linearMinHeight: TimeItSize.progressLinearHeight,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TimeItColorSemantic.onChrome;
          }
          return colors.mute;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.accent;
          return colors.surfaceElevated;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackOutlineWidth: const WidgetStatePropertyAll(TimeItBorder.widthNone),
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // Keep Material page transitions; spacing tokens live on widgets.
      extensions: const <ThemeExtension<dynamic>>[],
    ).copyWith(
      // Expose semantic spacing via Theme for catalog consumers if needed.
      // (Widgets prefer TimeItSpace / TimeItSize directly.)
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(TimeItSpace.s1),
        radius: const Radius.circular(TimeItRadius.sm),
      ),
    );
  }
}
