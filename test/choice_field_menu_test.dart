import 'package:doit_suite_ds/doit_suite_ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/app/app.dart';
import 'package:shopped/ui/choice_field.dart';
import 'package:shopped/ui/tip.dart';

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
    expect(closed.style?.fontSize, DoItTypography.sizeMd);

    await tester.tap(find.byType(ChoiceField<String>));
    await tester.pumpAndSettle();

    final menuAlpha = tester.widget<Text>(find.text('Alpha').last);
    final menuBeta = tester.widget<Text>(find.text('Beta'));
    expect(menuAlpha.style?.fontSize, DoItTypography.sizeMd);
    expect(menuBeta.style?.fontSize, DoItTypography.sizeMd);
    expect(menuAlpha.style?.fontSize, closed.style?.fontSize);
    expect(menuAlpha.style?.height, DoItTypography.lineTight);
    expect(menuBeta.style?.height, DoItTypography.lineTight);

    final first = tester.getRect(find.widgetWithText(MenuItemButton, 'Alpha'));
    final second = tester.getRect(find.widgetWithText(MenuItemButton, 'Beta'));
    expect(first.height, 40);
    expect(second.height, 40);
    expect(second.top, closeTo(first.bottom, 0.5));
  });

  test('theme dropdown and menu tokens keep the shared label size', () {
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      expect(
        theme.dropdownMenuTheme.textStyle?.fontSize,
        DoItTypography.sizeMd,
      );
      expect(
        theme.dropdownMenuTheme.textStyle?.fontFamily,
        contains('PlusJakartaSans'),
      );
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
      DoItTypography.sizeMd,
    );
    expect(
      tester.widget<Text>(find.text('New list')).style?.height,
      DoItTypography.lineTight,
    );
  });
}
