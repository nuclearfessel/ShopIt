import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:doit_suite_ds/doit_suite_ds.dart';

import '../data/providers.dart';
import 'desktop_shortcuts.dart';
import 'form_factor.dart';
import '../features/pantry/pantry_screen.dart';
import '../features/recipes/recipes_screen.dart';
import '../features/settings/device_link_controller.dart';
import '../features/guide/guide_window.dart';
import '../features/settings/settings_dialog.dart';
import 'theme_mode.dart';
import 'title_bar.dart';
import '../features/shopping/shopping_screen.dart';
import '../ui/shopit_icons.dart';
import '../ui/tip.dart';

GoRouter _createRouter() => GoRouter(
  initialLocation: '/shopping',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/shopping',
              builder: (_, _) => const ShoppingScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/pantry', builder: (_, _) => const PantryScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/recipes', builder: (_, _) => const RecipesScreen()),
          ],
        ),
      ],
    ),
  ],
);

/// Do-It Suite accent — alias of Foundations `color/accent/primary`.
Color get shoppedSeed => DoItColorPrimitive.accentPrimary;

/// Icons on Do-It Suite surfaces — Foundations fg for dark / ink for light.
Color get iconOnDark => DoItColorPrimitive.fgDark;
Color get iconOnLight => DoItColorPrimitive.ink;

ThemeData shoppedTheme(Brightness brightness) {
  final colors = DoItColorSemantic.of(brightness);
  final icon = brightness == Brightness.dark ? iconOnDark : iconOnLight;
  final base = DoItTheme.of(brightness);
  final scheme = base.colorScheme.copyWith(
    primary: colors.accent,
    onPrimary: colors.onAccent,
    secondary: colors.accent,
    onSecondary: colors.onAccent,
    error: colors.error,
    onError: colors.onAccent,
    surface: colors.bg,
    onSurface: colors.fg,
    outline: colors.line,
    outlineVariant: colors.line,
    surfaceTint: Colors.transparent,
    surfaceContainerLowest: colors.bg,
    surfaceContainerLow: colors.surface,
    surfaceContainer: colors.surfaceElevated,
    surfaceContainerHigh: colors.surface,
    // Totals bar. Separate from navigation (surfaceContainer) and the
    // cart panel (surfaceContainerHigh).
    surfaceContainerHighest: colors.surfaceElevated,
    secondaryContainer: colors.surfaceElevated,
    onSecondaryContainer: colors.accent,
  );

  IconThemeData iconFor(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return IconThemeData(
        color: colors.mute,
        size: DoItShopIt.iconNav,
        weight: 300,
        fill: 0,
      );
    }
    if (states.contains(WidgetState.selected)) {
      return IconThemeData(
        color: colors.accent,
        size: DoItShopIt.iconNav,
        weight: 300,
        fill: 0,
      );
    }
    return IconThemeData(
      color: icon,
      size: DoItShopIt.iconNav,
      weight: 300,
      fill: 0,
    );
  }

  TextStyle navLabel(Set<WidgetState> states) {
    final selected = states.contains(WidgetState.selected);
    return DoItTypography.subtitle.copyWith(
      fontSize: DoItShopIt.fontSizeNav,
      height: DoItTypography.lineTight,
      color: selected ? colors.accent : icon,
    );
  }

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bg,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: colors.bg,
      foregroundColor: colors.fg,
      surfaceTintColor: Colors.transparent,
      // Titles sit 16px from the left. An action button's drawn shape is
      // 40px inside a 48px tap target, so 12px of bar padding puts that
      // shape 16px from the right edge.
      actionsPadding: const EdgeInsets.only(right: 12),
      iconTheme: IconThemeData(
        color: icon,
        size: DoItSize.icon,
        weight: 300,
        fill: 0,
      ),
      actionsIconTheme: IconThemeData(
        color: icon,
        size: DoItSize.icon,
        weight: 300,
        fill: 0,
      ),
    ),
    cardTheme: base.cardTheme.copyWith(
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
    iconTheme: base.iconTheme.copyWith(color: icon, weight: 300, fill: 0),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: icon,
        disabledForegroundColor: colors.mute,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.surfaceElevated,
      iconTheme: WidgetStateProperty.resolveWith(iconFor),
      labelTextStyle: WidgetStateProperty.resolveWith(navLabel),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.surfaceElevated,
      selectedIconTheme: IconThemeData(
        color: colors.accent,
        size: DoItSize.icon,
        weight: 300,
        fill: 0,
      ),
      unselectedIconTheme: IconThemeData(
        color: icon,
        size: DoItSize.icon,
        weight: 300,
        fill: 0,
      ),
      selectedLabelTextStyle: DoItTypography.subtitle.copyWith(
        fontSize: DoItShopIt.fontSizeNav,
        height: DoItTypography.lineTight,
        color: colors.accent,
      ),
      unselectedLabelTextStyle: DoItTypography.subtitle.copyWith(
        fontSize: DoItShopIt.fontSizeNav,
        height: DoItTypography.lineTight,
        color: icon,
      ),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: DoItShopIt.categoryInset),
      minVerticalPadding: 10,
      titleTextStyle: DoItTypography.body.copyWith(color: colors.fg),
      subtitleTextStyle: DoItTypography.subtitle.copyWith(color: colors.mute),
    ),
  );
}

class ShoppedApp extends ConsumerStatefulWidget {
  const ShoppedApp({super.key, this.windowChrome = true});

  /// Draw the custom title bar (Windows only). Tests turn this off because it
  /// needs the window_manager plugin.
  final bool windowChrome;

  @override
  ConsumerState<ShoppedApp> createState() => _ShoppedAppState();
}

class _ShoppedAppState extends ConsumerState<ShoppedApp> {
  final _router = _createRouter();

  @override
  void dispose() {
    DesktopShortcutRegistry.clear();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps a saved link to the other device alive while the app is open.
    ref.watch(deviceLinkProvider);
    return MaterialApp.router(
      title: 'ShopIt',
      debugShowCheckedModeBanner: false,
      theme: shoppedTheme(Brightness.light),
      darkTheme: shoppedTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: _router,
      // On Windows the native title bar is hidden; draw our own.
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        final framed = widget.windowChrome && Platform.isWindows
            ? WindowFrame(child: content)
            : content;
        return DesktopShortcutScope(child: framed);
      },
    );
  }
}

/// Side rail when the window is not a phone. A phone uses the bottom bar.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _sections = [
    (ShopItIcons.shoppingCart, 'Shopping'),
    (ShopItIcons.pantry, 'Pantry'),
    (ShopItIcons.recipes, 'Recipes'),
  ];

  /// Switches screen. A message (like "Deleted 2 items - UNDO") belongs to the
  /// screen that showed it, so it is dismissed rather than following you.
  void _go(BuildContext context, int i) {
    ScaffoldMessenger.of(context).clearSnackBars();
    shell.goBranch(i, initialLocation: i == shell.currentIndex);
  }

  /// Opens settings over the current section. From Shopping, it can assign
  /// that list's tax rate.
  void _openSettings(BuildContext context, WidgetRef ref) {
    final list = shell.currentIndex == 0
        ? ref.read(openShoppingListProvider)
        : null;
    showAppSettings(context, listId: list?.id, listName: list?.name);
  }

  void _select(BuildContext context, WidgetRef ref, int i) {
    if (i == _sections.length) {
      _openSettings(context, ref);
      return;
    }
    _go(context, i);
  }

  void _closeSettingsIfOpen(BuildContext context) {
    final navigator = Navigator.of(context);
    var open = false;
    navigator.popUntil((route) {
      open = route.settings.name == settingsRouteName;
      return true;
    });
    if (open) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DesktopShortcutRegistry.bind(
      goSection: (index) {
        _closeSettingsIfOpen(context);
        _go(context, index);
      },
      openSettings: () => _openSettings(context, ref),
      openGuide: () => showShoppedGuide(context),
    );
    final icon = Theme.of(context).brightness == Brightness.dark
        ? iconOnDark
        : iconOnLight;
    final wide = !isPhoneSize(MediaQuery.sizeOf(context));
    final Widget page;
    if (wide) {
      page = Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) => _go(context, i),
              labelType: NavigationRailLabelType.all,
              trailingAtBottom: true,
              destinations: [
                for (final d in _sections)
                  NavigationRailDestination(
                    icon: Tip('Go to ${d.$2}', child: Icon(d.$1)),
                    selectedIcon: Tip('Go to ${d.$2}', child: Icon(d.$1)),
                    label: Text(d.$2),
                  ),
              ],
              trailing: _SettingsRailButton(
                color: icon,
                onPressed: () => _openSettings(context, ref),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: shell),
          ],
        ),
      );
    } else {
      page = Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => _select(context, ref, i),
          destinations: [
            for (final d in _sections)
              NavigationDestination(
                icon: Icon(d.$1),
                selectedIcon: Icon(d.$1),
                label: d.$2,
                tooltip: 'Go to ${d.$2}',
              ),
            NavigationDestination(
              icon: Icon(
                ShopItIcons.settings,
                color: icon,
                fill: ShopItIcons.settingsFill,
              ),
              selectedIcon: Icon(
                ShopItIcons.settings,
                color: icon,
                fill: ShopItIcons.settingsFill,
              ),
              label: 'Settings',
              tooltip: 'Settings',
            ),
          ],
        ),
      );
    }
    return page;
  }
}

/// Settings pinned to the bottom of the side rail.
///
/// The press and hover mark is the same 56×32 stadium the rail draws behind
/// Shopping, Pantry, and Recipes, not a shape around the icon and the label.
class _SettingsRailButton extends StatelessWidget {
  const _SettingsRailButton({required this.color, required this.onPressed});

  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label =
        NavigationRailTheme.of(context).unselectedLabelTextStyle ??
        theme.textTheme.labelMedium;
    final splash = colors.primary.a < 1
        ? colors.primary
        : colors.primary.withValues(alpha: 0.12);
    final hover = colors.primary.a < 1
        ? colors.primary
        : colors.primary.withValues(alpha: 0.04);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _RailIconInk(
        onTap: onPressed,
        splashColor: splash,
        hoverColor: hover,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: _RailIconInk.indicatorWidth,
                height: _RailIconInk.indicatorHeight,
                child: Center(
                  child: Tip(
                    'Settings',
                    child: Icon(
                      ShopItIcons.settings,
                      color: color,
                      size: DoItSize.icon,
                      fill: ShopItIcons.settingsFill,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text('Settings', style: label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ink highlight limited to the rail's icon stadium (56 wide, 32 tall).
class _RailIconInk extends InkResponse {
  const _RailIconInk({
    required super.child,
    required super.onTap,
    required super.splashColor,
    required super.hoverColor,
  }) : super(
         containedInkWell: true,
         highlightShape: BoxShape.rectangle,
         customBorder: const StadiumBorder(),
       );

  static const indicatorWidth = 56.0;
  static const indicatorHeight = 32.0;

  @override
  RectCallback getRectCallback(RenderBox referenceBox) {
    return () {
      final boxWidth = referenceBox.size.width;
      return Rect.fromLTWH(
        (boxWidth - indicatorWidth) / 2,
        0,
        indicatorWidth,
        indicatorHeight,
      );
    };
  }
}
