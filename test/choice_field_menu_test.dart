import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/app/app.dart';
import 'package:shopped/ui/choice_field.dart';
import 'package:shopped/ui/tip.dart';
import 'package:timeit_ds/timeit_ds.dart';

void main() {
  testWidgets('dropdown value and menu items share the menu label size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: shoppedTheme(Brightness.light),
        home: Scaffold(
          body: ChoiceField<String>(
            value: 'alpha',
            decoration: const InputDecoration(labelText: 'On this page'),
            choices: const [Choice('alpha', 'Alpha'), Choice('beta', 'Beta')],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    final closed = tester.widget<Text>(find.text('Alpha'));
    expect(closed.style?.fontSize, TimeItSize.dropdownLabelSize);

    await tester.tap(find.byType(ChoiceField<String>));
    await tester.pumpAndSettle();

    final menuAlpha = tester.widget<Text>(find.text('Alpha').last);
    final menuBeta = tester.widget<Text>(find.text('Beta'));
    expect(menuAlpha.style?.fontSize, TimeItSize.dropdownLabelSize);
    expect(menuBeta.style?.fontSize, TimeItSize.dropdownLabelSize);
    expect(menuAlpha.style?.fontSize, closed.style?.fontSize);
    expect(menuAlpha.style?.height, TimeItTypography.lineTight);
    expect(menuBeta.style?.height, TimeItTypography.lineTight);

    final first = tester.getRect(find.widgetWithText(MenuItemButton, 'Alpha'));
    final second = tester.getRect(find.widgetWithText(MenuItemButton, 'Beta'));
    expect(TimeItSize.menuItemHeight, 40);
    expect(first.height, 40);
    expect(second.height, 40);
    expect(second.top, closeTo(first.bottom + TimeItSize.menuItemGap, 0.5));
  });

  test('theme dropdown and menu tokens keep the shared label size', () {
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      expect(
        theme.dropdownMenuTheme.textStyle?.fontSize,
        TimeItSize.dropdownLabelSize,
      );
      expect(
        theme.menuButtonTheme.style?.textStyle?.resolve({})?.fontSize,
        TimeItSize.dropdownLabelSize,
      );
      expect(
        theme.menuButtonTheme.style?.textStyle?.resolve({})?.height,
        TimeItTypography.lineTight,
      );
      expect(
        theme.popupMenuTheme.textStyle?.height,
        TimeItTypography.lineTight,
      );
      expect(theme.menuButtonTheme.style?.minimumSize?.resolve({})?.height, 40);
      expect(
        theme.popupMenuTheme.textStyle?.fontSize,
        TimeItSize.dropdownLabelSize,
      );
      expect(theme.menuButtonTheme.style?.maximumSize?.resolve({})?.height, 40);
    }
  });

  testWidgets('overflow menu items are 40px and sit flush', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: shoppedTheme(Brightness.light),
        home: Scaffold(
          body: PopupMenuButton<String>(
            tooltip: 'List options',
            itemBuilder: (context) => [
              tipMenuItem(value: 'new', tip: 'New list', label: 'New list'),
              tipMenuItem(value: 'rename', tip: 'Rename list', label: 'Rename'),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('List options'));
    await tester.pumpAndSettle();

    final first = tester.getRect(
      find.widgetWithText(PopupMenuItem<String>, 'New list'),
    );
    final second = tester.getRect(
      find.widgetWithText(PopupMenuItem<String>, 'Rename'),
    );
    expect(first.height, 40);
    expect(second.height, 40);
    expect(second.top, closeTo(first.bottom, 0.5));
    expect(
      tester.widget<Text>(find.text('New list')).style?.fontSize,
      TimeItSize.dropdownLabelSize,
    );
    expect(
      tester.widget<Text>(find.text('New list')).style?.height,
      TimeItTypography.lineTight,
    );
  });
}
