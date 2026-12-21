import 'dart:async';
import 'dart:io' show Platform;

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

import '../../app/app.dart';
import '../../app/desktop_shortcuts.dart';
import '../../app/theme_mode.dart';
import '../../app/title_bar.dart';
import 'guide_page.dart';

/// Opens Using Shopped. Desktop uses a separate window; phones and tablets
/// keep the in-app page.
Future<void> showShoppedGuide(BuildContext context) async {
  if (guideOpensInSeparateWindow(Theme.of(context).platform)) {
    final opened = await openShoppedGuideWindow();
    if (opened) return;
  }
  if (!context.mounted) return;
  await Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => const GuidePage(),
      fullscreenDialog: true,
    ),
  );
}

/// Argument that marks the desktop Using Shopped window.
const shoppedGuideWindowArgument = 'guide';

/// Widget tests keep the in-app guide so a second OS window is not required.
@visibleForTesting
bool? debugGuideOpensInSeparateWindow;

/// Desktop Windows, Mac, and Linux open the guide in its own window.
bool guideOpensInSeparateWindow([TargetPlatform? platform]) {
  return debugGuideOpensInSeparateWindow ??
      guideHostIsDesktop(platform ?? defaultTargetPlatform);
}

bool isShoppedGuideWindow(String arguments) =>
    arguments == shoppedGuideWindowArgument;

/// Opens the guide window, or focuses the one already open.
///
/// Returns false when the window could not be created, so the caller can
/// fall back to the in-app page.
Future<bool> openShoppedGuideWindow() async {
  try {
    final existing = await _guideWindows();
    if (existing.isNotEmpty) {
      final window = existing.first;
      await window.show();
      await window.invokeMethod('window_focus');
      return true;
    }
    await WindowController.create(
      const WindowConfiguration(
        arguments: shoppedGuideWindowArgument,
        hiddenAtLaunch: true,
      ),
    );
    return true;
  } on Object {
    return false;
  }
}

/// Closes every open guide window. Used when the main Shopped window closes.
Future<void> closeShoppedGuideWindows() async {
  try {
    for (final window in await _guideWindows()) {
      await window.invokeMethod('window_close');
    }
  } on Object {
    // The main window is already closing.
  }
}

/// Tells an open guide window about a new Appearance choice.
Future<void> syncShoppedGuideWindowTheme(ThemeMode mode) async {
  try {
    for (final window in await _guideWindows()) {
      await window.invokeMethod('window_theme', mode.name);
    }
  } on Object {
    // The guide window may already be closed.
  }
}

Future<List<WindowController>> _guideWindows() async {
  final windows = await WindowController.getAll();
  return [
    for (final window in windows)
      if (isShoppedGuideWindow(window.arguments)) window,
  ];
}

Future<WindowController?> _mainShoppedWindow() async {
  final windows = await WindowController.getAll();
  for (final window in windows) {
    if (!isShoppedGuideWindow(window.arguments)) return window;
  }
  return null;
}

/// Sends a guide-window shortcut to the main Shopped window.
Future<void> forwardGuideShortcut(String method, [Object? arguments]) async {
  try {
    final main = await _mainShoppedWindow();
    if (main == null) return;
    await main.invokeMethod(method, arguments);
  } on Object {
    // The main window may already be closed.
  }
}

/// Starts the dedicated guide window. This engine does not open the database.
Future<void> startShoppedGuideWindow() async {
  await windowManager.ensureInitialized();
  final controller = await WindowController.fromCurrentEngine();
  final themeMode = ValueNotifier(await loadThemeMode());
  await controller.setWindowMethodHandler((call) async {
    switch (call.method) {
      case 'window_focus':
        await windowManager.show();
        await windowManager.focus();
        return null;
      case 'window_close':
        await windowManager.close();
        return null;
      case 'window_theme':
        final name = call.arguments as String? ?? '';
        themeMode.value = ThemeMode.values.firstWhere(
          (mode) => mode.name == name,
          orElse: () => ThemeMode.system,
        );
        return null;
      default:
        throw MissingPluginException('Not implemented: ${call.method}');
    }
  });
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      title: 'Using Shopped',
      size: const Size(1100, 760),
      minimumSize: const Size(640, 520),
      center: true,
      titleBarStyle: Platform.isWindows
          ? TitleBarStyle.hidden
          : TitleBarStyle.normal,
    ),
    () async {
      await windowManager.show();
      await windowManager.focus();
    },
  );
  runApp(GuideWindowApp(themeMode: themeMode));
}

/// Using Shopped in its own desktop window.
class GuideWindowApp extends StatelessWidget {
  const GuideWindowApp({super.key, required this.themeMode});

  final ValueNotifier<ThemeMode> themeMode;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Using Shopped',
          debugShowCheckedModeBanner: false,
          theme: shoppedTheme(Brightness.light),
          darkTheme: shoppedTheme(Brightness.dark),
          themeMode: mode,
          home: DesktopShortcutScope(
            bindings: desktopShortcutBindings(
              onSection: (index) =>
                  unawaited(forwardGuideShortcut('window_section', index)),
              onSettings: () =>
                  unawaited(forwardGuideShortcut('window_settings')),
              onGuide: windowManager.focus,
            ),
            child: GuidePage(onClose: windowManager.close),
          ),
          builder: (context, child) => Platform.isWindows
              ? WindowFrame(
                  title: 'Using Shopped',
                  child: child ?? const SizedBox.shrink(),
                )
              : child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

/// Closes the guide window when the main Shopped window closes.
class CloseGuideWithMainWindow extends WindowListener {
  @override
  void onWindowClose() {
    unawaited(closeShoppedGuideWindows());
  }
}
