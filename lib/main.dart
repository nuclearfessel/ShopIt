import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';

import 'app/app.dart';
import 'app/desktop_shortcuts.dart';
import 'app/form_factor.dart';
import 'app/theme_mode.dart';
import 'data/database.dart';
import 'data/providers.dart';
import 'features/guide/guide_window.dart';
import 'features/settings/list_handoff.dart';

final _closeGuideWithMainWindow = CloseGuideWithMainWindow();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (await _startGuideWindowIfNeeded()) return;
  // Phones stay portrait, including the barcode camera. Tablets rotate.
  if ((Platform.isAndroid || Platform.isIOS) && hostIsPhone()) {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }
  if (Platform.isWindows || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow(
      WindowOptions(
        title: 'Shopped',
        size: const Size(1000, 720),
        // Narrower than this the layouts can't fit.
        minimumSize: const Size(360, 520),
        // Windows draws its own title bar. Mac keeps the system one.
        titleBarStyle: Platform.isWindows
            ? TitleBarStyle.hidden
            : TitleBarStyle.normal,
      ),
      () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
    themeModeSync = syncShoppedGuideWindowTheme;
    windowManager.addListener(_closeGuideWithMainWindow);
    await _listenForGuideWindowShortcuts();
    listenForNativeDesktopShortcuts();
  }
  final db = await openAppDatabase();
  final themeMode = await loadThemeMode();
  final listHandoff = await loadListHandoff();
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialThemeModeProvider.overrideWithValue(themeMode),
        initialListHandoffProvider.overrideWithValue(listHandoff),
      ],
      child: const ShoppedApp(),
    ),
  );
}

/// Lets the guide window ask the main window to change section or open Settings.
Future<void> _listenForGuideWindowShortcuts() async {
  try {
    final current = await WindowController.fromCurrentEngine();
    await current.setWindowMethodHandler((call) async {
      switch (call.method) {
        case 'window_section':
          final index = call.arguments is int
              ? call.arguments as int
              : int.tryParse('${call.arguments}') ?? -1;
          if (index >= 0) DesktopShortcutRegistry.goSection?.call(index);
          await windowManager.show();
          await windowManager.focus();
          return null;
        case 'window_settings':
          DesktopShortcutRegistry.openSettings?.call();
          await windowManager.show();
          await windowManager.focus();
          return null;
        case 'window_guide':
          DesktopShortcutRegistry.openGuide?.call();
          return null;
        default:
          throw MissingPluginException('Not implemented: ${call.method}');
      }
    });
  } on Object {
    // Shortcuts still work in the main window without the guide channel.
  }
}

/// The guide window is a second Flutter engine with its own arguments.
Future<bool> _startGuideWindowIfNeeded() async {
  if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    return false;
  }
  try {
    final current = await WindowController.fromCurrentEngine();
    if (!isShoppedGuideWindow(current.arguments)) return false;
    await startShoppedGuideWindow();
    return true;
  } on Object {
    return false;
  }
}
