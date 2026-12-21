import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/form_factor.dart';
import '../../ui/choice_field.dart';
import '../../ui/keyline/keyline_icon.dart';
import '../../ui/tip.dart';
import 'guide_document.dart';

/// Reading column for a desktop window or a landscape tablet.
const guideContentMaxWidth = 720.0;

/// Left section list on a wide guide.
const guideNavWidth = 220.0;

/// Side-by-side nav needs this much window width, matching the site guide.
const guideSideNavBreakpoint = 900.0;

const guideContentKey = Key('guide-content');
const guideSideNavKey = Key('guide-side-nav');
const guideBackToTopKey = Key('guide-back-to-top');

bool guideHostIsDesktop(TargetPlatform platform) => switch (platform) {
  TargetPlatform.windows ||
  TargetPlatform.macOS ||
  TargetPlatform.linux => true,
  _ => false,
};

/// Desktop windows, including half screen, and landscape tablets keep a
/// readable column. Phones and portrait tablets keep the stacked page.
bool guideUsesWideLayout({
  required Size size,
  required TargetPlatform platform,
}) {
  if (isPhoneSize(size)) return false;
  if (guideHostIsDesktop(platform)) return true;
  return size.width >= size.height;
}

bool guideShowsSideNav({
  required Size size,
  required TargetPlatform platform,
}) =>
    guideUsesWideLayout(size: size, platform: platform) &&
    size.width >= guideSideNavBreakpoint;

/// Keeps a screenshot at its usage.md width, shrinking only when the column
/// is narrower than that width.
double guideShotDisplayWidth({
  required double declaredWidth,
  required double availableWidth,
}) {
  if (availableWidth <= 0) return 0;
  if (declaredWidth <= 0) return availableWidth;
  return declaredWidth < availableWidth ? declaredWidth : availableWidth;
}

/// In-app user guide. The words and screenshots come from docs/usage.md.
class GuidePage extends StatefulWidget {
  const GuidePage({super.key, this.onClose});

  /// Closes a separate guide window. The in-app page pops instead.
  final VoidCallback? onClose;

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  late final Future<GuideDocument> _document = _load();
  final _keys = <String, GlobalKey>{};
  final _scroll = ScrollController();
  var _showBackToTop = false;

  Future<GuideDocument> _load() async {
    final markdown = await rootBundle.loadString('docs/usage.md');
    return parseGuide(markdown);
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_syncBackToTop);
  }

  @override
  void dispose() {
    _scroll.removeListener(_syncBackToTop);
    _scroll.dispose();
    super.dispose();
  }

  void _syncBackToTop() {
    final show = _scroll.hasClients && _scroll.offset > 0;
    if (show == _showBackToTop) return;
    setState(() => _showBackToTop = show);
  }

  Future<void> _jump(String id) async {
    final target = _keys[id]?.currentContext;
    if (target == null) return;
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 280),
      alignment: 0.05,
    );
  }

  Future<void> _backToTop() async {
    if (!_scroll.hasClients) return;
    await _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Using Shopped'),
        actions: [
          IconButton(
            tooltip: 'Close the user guide',
            icon: const KeylineIcon(KeylineIcons.x),
            onPressed: () {
              final close = widget.onClose;
              if (close != null) {
                close();
              } else {
                Navigator.of(context, rootNavigator: true).pop();
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<GuideDocument>(
          future: _document,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text('The user guide could not be opened.'),
              );
            }
            final document = snapshot.data;
            if (document == null) {
              return const Center(child: CircularProgressIndicator());
            }
            for (final section in document.sections) {
              _keys.putIfAbsent(section.id, GlobalKey.new);
            }
            final size = MediaQuery.sizeOf(context);
            final platform = Theme.of(context).platform;
            final wide = guideUsesWideLayout(size: size, platform: platform);
            final sideNav = guideShowsSideNav(size: size, platform: platform);
            final body = _GuideBody(
              document: document,
              keys: _keys,
              scroll: _scroll,
              maxWidth: wide ? guideContentMaxWidth : double.infinity,
            );
            final page = sideNav
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: guideNavWidth,
                        child: _GuideSideNav(
                          jumps: document.jumps,
                          onJump: _jump,
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  )
                : Column(
                    children: [
                      _JumpBar(
                        jumps: document.jumps,
                        onJump: _jump,
                        maxWidth: wide ? guideContentMaxWidth : double.infinity,
                      ),
                      Expanded(child: body),
                    ],
                  );
            return Stack(
              children: [
                page,
                if (_showBackToTop)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: _BackToTopButton(onPressed: _backToTop),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BackToTopButton extends StatelessWidget {
  const _BackToTopButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tip(
      'Back to top',
      child: Material(
        key: guideBackToTopKey,
        color: scheme.surfaceContainerHigh,
        elevation: 2,
        shadowColor: scheme.shadow.withValues(alpha: 0.28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              'Back to top',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideBody extends StatelessWidget {
  const _GuideBody({
    required this.document,
    required this.keys,
    required this.scroll,
    required this.maxWidth,
  });

  final GuideDocument document;
  final Map<String, GlobalKey> keys;
  final ScrollController scroll;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        key: guideContentKey,
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 72),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final block in document.intro) _GuideBlockView(block),
              for (final section in document.sections) ...[
                const SizedBox(height: 28),
                KeyedSubtree(
                  key: keys[section.id],
                  child: Text(
                    section.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 12),
                for (final block in section.blocks) _GuideBlockView(block),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideSideNav extends StatelessWidget {
  const _GuideSideNav({required this.jumps, required this.onJump});

  final List<GuideJump> jumps;
  final ValueChanged<String> onJump;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      key: guideSideNavKey,
      color: theme.colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Text('On this page', style: theme.textTheme.labelLarge),
          ),
          for (final jump in jumps)
            ListTile(
              dense: true,
              title: Text(jump.label),
              onTap: () => onJump(jump.id),
            ),
        ],
      ),
    );
  }
}

class _JumpBar extends StatefulWidget {
  const _JumpBar({
    required this.jumps,
    required this.onJump,
    this.maxWidth = double.infinity,
  });

  final List<GuideJump> jumps;
  final ValueChanged<String> onJump;
  final double maxWidth;

  @override
  State<_JumpBar> createState() => _JumpBarState();
}

class _JumpBarState extends State<_JumpBar> {
  String? _section;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Tip(
              'Jump to a guide section',
              child: ChoiceField<String>(
                value: _section,
                decoration: const InputDecoration(labelText: 'On this page'),
                choices: [
                  for (final jump in widget.jumps) Choice(jump.id, jump.label),
                ],
                onChanged: (id) {
                  setState(() => _section = id);
                  widget.onJump(id);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideBlockView extends StatelessWidget {
  const _GuideBlockView(this.block);

  final GuideBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    switch (block.kind) {
      case GuideBlockKind.subhead:
        return Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10),
          child: Text(block.text, style: theme.textTheme.titleMedium),
        );
      case GuideBlockKind.body:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _GuideRichText(block.text),
        );
      case GuideBlockKind.numbered:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < block.items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 24, child: Text('${i + 1}.')),
                      Expanded(child: _GuideRichText(block.items[i])),
                    ],
                  ),
                ),
            ],
          ),
        );
      case GuideBlockKind.bullets:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in block.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 24, child: Text('•')),
                      Expanded(child: _GuideRichText(item)),
                    ],
                  ),
                ),
            ],
          ),
        );
      case GuideBlockKind.shot:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = guideShotDisplayWidth(
                declaredWidth: block.width,
                availableWidth: constraints.maxWidth,
              );
              final dpr = MediaQuery.devicePixelRatioOf(context);
              return Column(
                children: [
                  Image.asset(
                    block.asset,
                    key: Key('guide-shot-${block.asset}'),
                    width: width,
                    cacheWidth: width <= 0 ? null : (width * dpr).round(),
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    semanticLabel: block.text.isEmpty ? null : block.text,
                  ),
                  if (block.text.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      width: width,
                      child: Text(
                        block.text,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      case GuideBlockKind.table:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              for (final row in block.rows.skip(1))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 44, child: _GuideRichText(row.first)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GuideRichText(row.length > 1 ? row[1] : ''),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
    }
  }
}

class _GuideRichText extends StatelessWidget {
  const _GuideRichText(this.source);

  final String source;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodyMedium,
        children: guideInlineSpans(context, source),
      ),
    );
  }
}

/// Turns a usage.md snippet into text, bold, and inline icon spans.
List<InlineSpan> guideInlineSpans(BuildContext context, String source) {
  final spans = <InlineSpan>[];
  final pattern = RegExp(
    r'<img\s+[^>]*src="([^"]+)"[^>]*>|\*\*([^*]+)\*\*',
    caseSensitive: false,
  );
  var start = 0;
  for (final match in pattern.allMatches(source)) {
    if (match.start > start) {
      spans.add(TextSpan(text: _plain(source.substring(start, match.start))));
    }
    final src = match.group(1);
    if (src != null) {
      final width = src.contains('icons/') ? 22.0 : 28.0;
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Image.asset(
              guideAssetPath(src),
              width: width,
              height: width,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: match.group(2),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    }
    start = match.end;
  }
  if (start < source.length) {
    spans.add(TextSpan(text: _plain(source.substring(start))));
  }
  return spans;
}

String _plain(String text) => text
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>');
