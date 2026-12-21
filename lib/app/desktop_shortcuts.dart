import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Desktop shortcuts use Ctrl on Windows and Linux, and Command on Mac.
bool get desktopHasShortcuts => switch (defaultTargetPlatform) {
  TargetPlatform.windows ||
  TargetPlatform.macOS ||
  TargetPlatform.linux => true,
  _ => false,
};

/// Builds a desktop shortcut. Mac uses Command wherever Windows uses Ctrl.
SingleActivator desktopActivator(
  LogicalKeyboardKey key, {
  bool alt = false,
  TargetPlatform? platform,
}) {
  final mac = (platform ?? defaultTargetPlatform) == TargetPlatform.macOS;
  return SingleActivator(key, control: !mac, meta: mac, alt: alt);
}

/// Actions the main Shopped window performs for desktop shortcuts.
class DesktopShortcutRegistry {
  static void Function(int index)? goSection;
  static VoidCallback? openSettings;
  static VoidCallback? openGuide;

  static void bind({
    required void Function(int index) goSection,
    required VoidCallback openSettings,
    required VoidCallback openGuide,
  }) {
    DesktopShortcutRegistry.goSection = goSection;
    DesktopShortcutRegistry.openSettings = openSettings;
    DesktopShortcutRegistry.openGuide = openGuide;
  }

  static void clear() {
    goSection = null;
    openSettings = null;
    openGuide = null;
  }
}

/// Shortcut map for the main window, or for a window that runs [onSection]
/// and the other callbacks itself.
Map<ShortcutActivator, VoidCallback> desktopShortcutBindings({
  void Function(int index)? onSection,
  VoidCallback? onSettings,
  VoidCallback? onGuide,
  TargetPlatform? platform,
}) {
  if (!(platform == null
      ? desktopHasShortcuts
      : switch (platform) {
          TargetPlatform.windows ||
          TargetPlatform.macOS ||
          TargetPlatform.linux => true,
          _ => false,
        })) {
    return const {};
  }
  void section(int index) =>
      (onSection ?? DesktopShortcutRegistry.goSection)?.call(index);
  return {
    desktopActivator(LogicalKeyboardKey.digit1, platform: platform): () =>
        section(0),
    desktopActivator(LogicalKeyboardKey.numpad1, platform: platform): () =>
        section(0),
    desktopActivator(LogicalKeyboardKey.digit2, platform: platform): () =>
        section(1),
    desktopActivator(LogicalKeyboardKey.numpad2, platform: platform): () =>
        section(1),
    desktopActivator(LogicalKeyboardKey.digit3, platform: platform): () =>
        section(2),
    desktopActivator(LogicalKeyboardKey.numpad3, platform: platform): () =>
        section(2),
    desktopActivator(LogicalKeyboardKey.comma, platform: platform): () =>
        (onSettings ?? DesktopShortcutRegistry.openSettings)?.call(),
    desktopActivator(
      LogicalKeyboardKey.keyG,
      alt: true,
      platform: platform,
    ): () =>
        (onGuide ?? DesktopShortcutRegistry.openGuide)?.call(),
  };
}

const _nativeShortcutChannel = MethodChannel('shopped/desktop_shortcuts');

/// Windows delivers Ctrl+Alt as a menu chord, so the runner forwards G here.
void listenForNativeDesktopShortcuts() {
  if (defaultTargetPlatform != TargetPlatform.windows) return;
  _nativeShortcutChannel.setMethodCallHandler((call) async {
    switch (call.method) {
      case 'goSection':
        final index = call.arguments is int
            ? call.arguments as int
            : int.tryParse('${call.arguments}') ?? -1;
        if (index >= 0) DesktopShortcutRegistry.goSection?.call(index);
      case 'openSettings':
        DesktopShortcutRegistry.openSettings?.call();
      case 'openGuide':
        DesktopShortcutRegistry.openGuide?.call();
    }
    return null;
  });
}

/// Listens for desktop shortcuts above the navigator, including Settings.
class DesktopShortcutScope extends StatelessWidget {
  const DesktopShortcutScope({super.key, required this.child, this.bindings});

  final Widget child;
  final Map<ShortcutActivator, VoidCallback>? bindings;

  @override
  Widget build(BuildContext context) {
    final map = bindings ?? desktopShortcutBindings();
    if (map.isEmpty) return child;
    return CallbackShortcuts(
      bindings: map,
      child: Focus(autofocus: true, child: child),
    );
  }
}
