import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/features/guide/guide_page.dart';
import 'package:shopped/features/guide/guide_window.dart';
import 'package:shopped/features/settings/settings_dialog.dart';

import 'support/harness.dart';

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  required LogicalKeyboardKey modifier,
  bool alt = false,
}) async {
  await tester.sendKeyDownEvent(modifier);
  if (alt) await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyDownEvent(key);
  await tester.sendKeyUpEvent(key);
  if (alt) await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Ctrl+, opens Settings on Windows', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpShopped(tester);
      await _press(
        tester,
        LogicalKeyboardKey.comma,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.byType(SettingsDrawer), findsOneWidget);
      expect(find.byType(SettingsDialog), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Command+, opens Settings on Mac', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pumpShopped(tester);
      await _press(
        tester,
        LogicalKeyboardKey.comma,
        modifier: LogicalKeyboardKey.metaLeft,
      );
      expect(find.byType(SettingsDrawer), findsOneWidget);
      expect(find.byType(SettingsDialog), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Ctrl+1, Ctrl+2, and Ctrl+3 switch sections on Windows', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpShopped(tester);
      expect(find.text('Milk'), findsOneWidget);

      await _press(
        tester,
        LogicalKeyboardKey.digit2,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.text('Yogurt'), findsOneWidget);

      await _press(
        tester,
        LogicalKeyboardKey.digit3,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(
        find.text('No recipes yet. Add one to plan a shop.'),
        findsOneWidget,
      );

      await _press(
        tester,
        LogicalKeyboardKey.digit1,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.text('Milk'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Command+2 opens Pantry on Mac', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pumpShopped(tester);
      await _press(
        tester,
        LogicalKeyboardKey.digit2,
        modifier: LogicalKeyboardKey.metaLeft,
      );
      expect(find.text('Yogurt'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Ctrl+Alt+G opens the user guide on Windows', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    debugGuideOpensInSeparateWindow = false;
    try {
      await pumpShopped(tester);
      await _press(
        tester,
        LogicalKeyboardKey.keyG,
        modifier: LogicalKeyboardKey.controlLeft,
        alt: true,
      );
      for (var i = 0; i < 80; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        if (find.byType(GuidePage).evaluate().isNotEmpty) break;
      }
      expect(find.byType(GuidePage), findsOneWidget);
      expect(find.text('Using Shopped'), findsOneWidget);
    } finally {
      debugGuideOpensInSeparateWindow = null;
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Ctrl+2 closes Settings and opens Pantry', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      await pumpShopped(tester);
      await _press(
        tester,
        LogicalKeyboardKey.comma,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.byType(SettingsDrawer), findsOneWidget);
      await _press(
        tester,
        LogicalKeyboardKey.digit2,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.byType(SettingsDrawer), findsNothing);
      expect(find.text('Yogurt'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Ctrl+2 does nothing on Android', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await pumpShopped(tester, width: 390, height: 844);
      await _press(
        tester,
        LogicalKeyboardKey.digit2,
        modifier: LogicalKeyboardKey.controlLeft,
      );
      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Yogurt'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
