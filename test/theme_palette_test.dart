import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/app/app.dart';
import 'package:shopped/app/title_bar.dart';
import 'package:shopped/ui/category_color.dart';
import 'package:shopped/ui/keyline/keyline_icon.dart';

void main() {
  final cases = <Brightness, _Palette>{
    Brightness.light: const _Palette(
      background: Color(0xFFF7F6F3),
      cards: Color(0xFFFFFFFF),
      raised: Color(0xFFFFFFFF),
      totals: Color(0xFFEFEDE8),
      text: Color(0xFF161618),
      mute: Color(0xFF6B6B76),
      icon: iconOnLight,
    ),
    Brightness.dark: const _Palette(
      background: Color(0xFF0B0B0C),
      cards: Color(0xFF161618),
      raised: Color(0xFF161618),
      totals: Color(0xFF1C1C1F),
      text: Color(0xFFF4F4F5),
      mute: Color(0xFF9A9AA3),
      icon: iconOnDark,
    ),
  };

  test('both themes use the TimeIt accent and surfaces', () {
    expect(shoppedSeed, const Color(0xFFAF4D00));
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      final scheme = theme.colorScheme;
      expect(scheme.primary, shoppedSeed);
      expect(scheme.onPrimary, const Color(0xFFFFFFFF));
      expect(scheme.error, const Color(0xFFB00020));
      expect(scheme.surfaceTint, Colors.transparent);
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        contains('PlusJakartaSans'),
      );
      expect(theme.textTheme.bodyMedium?.height, 1.5);
      expect(theme.textTheme.titleLarge?.height, 1.28);
      expect(theme.textTheme.bodySmall?.height, 1.45);
    }
  });

  test('each fixed role keeps its own color', () {
    for (final brightness in Brightness.values) {
      final palette = cases[brightness]!;
      final scheme = shoppedTheme(brightness).colorScheme;
      expect(scheme.surface, palette.background);
      expect(scheme.surfaceContainerLowest, palette.background);
      expect(scheme.onSurface, palette.text);
      expect(scheme.surfaceContainerLow, palette.cards);
      expect(scheme.surfaceContainer, palette.totals);
      expect(scheme.surfaceContainerHigh, palette.raised);
      expect(scheme.surfaceContainerHighest, palette.totals);
      expect({palette.background, palette.cards, palette.totals}, hasLength(3));
    }
  });

  test('components use the fixed surfaces, text, and icon accent', () {
    for (final brightness in Brightness.values) {
      final palette = cases[brightness]!;
      final theme = shoppedTheme(brightness);
      final scheme = theme.colorScheme;
      expect(theme.scaffoldBackgroundColor, palette.background);
      expect(theme.cardTheme.color, palette.cards);
      expect(theme.cardTheme.surfaceTintColor, Colors.transparent);
      expect(theme.dialogTheme.backgroundColor, palette.cards);
      expect(theme.dialogTheme.surfaceTintColor, Colors.transparent);
      expect(theme.appBarTheme.backgroundColor, palette.background);
      expect(theme.appBarTheme.foregroundColor, palette.text);
      expect(theme.appBarTheme.surfaceTintColor, Colors.transparent);
      expect(theme.appBarTheme.iconTheme?.color, palette.icon);
      expect(theme.iconTheme.color, palette.icon);
      expect(theme.navigationBarTheme.backgroundColor, palette.cards);
      expect(theme.navigationRailTheme.backgroundColor, palette.cards);
      expect(
        theme.navigationBarTheme.indicatorColor,
        scheme.secondaryContainer,
      );
      expect(
        theme.navigationBarTheme.iconTheme?.resolve({
          WidgetState.selected,
        })?.color,
        scheme.onSecondaryContainer,
      );
      expect(
        theme.navigationBarTheme.iconTheme?.resolve({})?.color,
        palette.icon,
      );
      expect(
        theme.navigationRailTheme.selectedIconTheme?.color,
        scheme.onSecondaryContainer,
      );
      expect(
        theme.navigationRailTheme.unselectedIconTheme?.color,
        palette.icon,
      );
      expect(
        theme.navigationBarTheme.labelTextStyle?.resolve({})?.fontSize,
        12,
      );
      expect(theme.navigationRailTheme.unselectedLabelTextStyle?.fontSize, 12);
      expect(theme.navigationBarTheme.iconTheme?.resolve({})?.size, 20);
      expect(theme.navigationRailTheme.unselectedIconTheme?.size, 20);
      expect(
        theme.listTileTheme.contentPadding,
        const EdgeInsets.symmetric(horizontal: 16),
      );
      expect(theme.floatingActionButtonTheme.backgroundColor, shoppedSeed);
      expect(
        theme.floatingActionButtonTheme.foregroundColor,
        theme.colorScheme.onPrimary,
      );
      expect(
        theme.iconButtonTheme.style?.foregroundColor?.resolve({}),
        palette.icon,
      );
      expect(
        theme.iconButtonTheme.style?.foregroundColor?.resolve({
          WidgetState.disabled,
        }),
        palette.mute,
      );
      expect(theme.inputDecorationTheme.hintStyle?.color, palette.mute);
      expect(theme.inputDecorationTheme.labelStyle?.color, palette.mute);
      expect(theme.inputDecorationTheme.floatingLabelStyle?.color, shoppedSeed);
      expect(theme.primaryIconTheme.color, isNot(palette.icon));
    }
  });

  testWidgets('a primary button keeps the generated foreground', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          home: Scaffold(
            body: FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final foreground = IconTheme.of(tester.element(find.byIcon(Icons.add)))
          .color;
      expect(foreground, theme.colorScheme.onPrimary);
      expect(
        foreground,
        isNot(brightness == Brightness.dark ? iconOnDark : iconOnLight),
      );
    }
  });

  testWidgets('the floating button uses the TimeIt accent fill', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          home: Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
          ),
        ),
      );
      final button = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      expect(button.backgroundColor, isNull);
      expect(theme.floatingActionButtonTheme.backgroundColor, shoppedSeed);
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.add))).color,
        theme.colorScheme.onPrimary,
      );
    }
  });

  test('automatic category lightness stays 0.42 and 0.62', () {
    const names = ['Produce', 'Bakery', 'Dairy & Eggs', 'Spices'];
    for (final name in names) {
      final light = HSLColor.fromColor(
        automaticCategoryColor(name, Brightness.light),
      );
      final dark = HSLColor.fromColor(
        automaticCategoryColor(name, Brightness.dark),
      );
      expect(light.lightness, closeTo(0.42, 0.02));
      expect(dark.lightness, closeTo(0.62, 0.02));
      expect(light.saturation, closeTo(0.5, 0.05));
      expect(dark.saturation, closeTo(0.5, 0.05));
      expect((light.hue - dark.hue).abs(), lessThan(1));
    }
    expect(
      automaticCategoryColor('Produce', Brightness.light),
      isNot(automaticCategoryColor('Bakery', Brightness.light)),
    );
    // A stored choice is a plain color. The generator is not applied to it.
    expect(
      const Color(0xFFE53935),
      isNot(automaticCategoryColor('Produce', Brightness.light)),
    );
  });

  testWidgets('Close turns the generated error color on hover', (tester) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('window_manager'), (
      call,
    ) async {
      if (call.method == 'isMaximized') return false;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        null,
      ),
    );

    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          home: const Scaffold(
            body: Align(alignment: Alignment.topCenter, child: AppTitleBar()),
          ),
        ),
      );
      await tester.pump();

      KeylineIcon closeIcon() => tester.widget<KeylineIcon>(
        find.descendant(
          of: find.byTooltip('Close'),
          matching: find.byType(KeylineIcon),
        ),
      );

      final accent = brightness == Brightness.dark ? iconOnDark : iconOnLight;
      expect(closeIcon().color, accent);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.byTooltip('Close')));
      await tester.pump();

      expect(closeIcon().color, theme.colorScheme.onError);
      expect(closeIcon().color, isNot(shoppedSeed));
      expect(closeIcon().color, isNot(accent));
      expect(
        _contrast(theme.colorScheme.onError, theme.colorScheme.error),
        greaterThanOrEqualTo(3),
      );
      await gesture.removePointer();
    }
  });
}

class _Palette {
  const _Palette({
    required this.background,
    required this.cards,
    required this.raised,
    required this.totals,
    required this.text,
    required this.mute,
    required this.icon,
  });

  final Color background;
  final Color cards;
  final Color raised;
  final Color totals;
  final Color text;
  final Color mute;
  final Color icon;
}

double _channel(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);
