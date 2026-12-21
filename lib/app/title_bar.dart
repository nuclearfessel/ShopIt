import 'package:flutter/material.dart';
import 'package:doit_suite_ds/doit_suite_ds.dart';
import 'package:window_manager/window_manager.dart';

import '../ui/shopit_icons.dart';
import '../ui/tip.dart';

/// Custom window title bar that replaces the native Windows one so the whole
/// window, chrome included, is drawn in the app's own style.
class AppTitleBar extends StatefulWidget {
  const AppTitleBar({super.key, this.title = 'ShopIt'});

  final String title;

  @override
  State<AppTitleBar> createState() => _AppTitleBarState();
}

class _AppTitleBarState extends State<AppTitleBar> with WindowListener {
  bool _maximized = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    windowManager
        .isMaximized()
        .then((v) {
          if (mounted) setState(() => _maximized = v);
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowMaximize() => setState(() => _maximized = true);

  @override
  void onWindowUnmaximize() => setState(() => _maximized = false);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lime = IconTheme.of(context).color ?? scheme.primary;
    return Material(
      color: scheme.surfaceContainer,
      child: SizedBox(
        height: DoItShopIt.titleBarHeight,
        child: Row(
          children: [
            Expanded(
              child: DragToMoveArea(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onDoubleTap: _toggleMaximize,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: DoItShopIt.titleBarPaddingX,
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/app_icon.png',
                          width: DoItShopIt.titleBarMark,
                          height: DoItShopIt.titleBarMark,
                          filterQuality: FilterQuality.medium,
                        ),
                        const SizedBox(width: DoItShopIt.titleBarGap),
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _Dot(
              tooltip: 'Minimize',
              icon: ShopItIcons.remove,
              color: lime,
              onTap: () => windowManager.minimize(),
            ),
            _Dot(
              tooltip: _maximized ? 'Restore' : 'Maximize',
              icon: _maximized ? ShopItIcons.restore : ShopItIcons.maximize,
              color: lime,
              onTap: _toggleMaximize,
            ),
            _Dot(
              tooltip: 'Close',
              icon: ShopItIcons.close,
              color: lime,
              hover: scheme.error,
              onTap: () => windowManager.close(),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleMaximize() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }
}

/// Round window button.
class _Dot extends StatefulWidget {
  const _Dot({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
    this.hover,
  });
  final String tooltip;
  final IconData icon;
  final Color color;
  final Color? hover;
  final VoidCallback onTap;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final bg = _over
        ? (widget.hover ?? widget.color).withValues(
            alpha: widget.hover != null ? 1 : 0.18,
          )
        : Colors.transparent;
    return Tip(
      widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(
              widget.icon,
              size: 16,
              color: _over && widget.hover != null
                  ? DoItColorSemantic.onChrome
                  : widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

/// The window's frame: our own title bar above the app.
///
/// The title bar sits above the app's navigator, which is where tooltips get
/// their overlay from. This frame supplies an overlay of its own so the title
/// bar buttons can show tooltips like every other control.
class WindowFrame extends StatefulWidget {
  const WindowFrame({super.key, required this.child, this.title = 'ShopIt'});

  final Widget child;
  final String title;

  @override
  State<WindowFrame> createState() => _WindowFrameState();
}

class _WindowFrameState extends State<WindowFrame> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (context) => Column(
      children: [
        AppTitleBar(title: widget.title),
        Expanded(child: widget.child),
      ],
    ),
  );

  @override
  void didUpdateWidget(WindowFrame old) {
    super.didUpdateWidget(old);
    if (old.child != widget.child || old.title != widget.title) {
      _entry.markNeedsBuild();
    }
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}
