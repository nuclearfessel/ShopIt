import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/radius.dart';
import '../tokens/typography.dart';

/// Segmented Control — Figma `Segmented Control`.
///
/// Same accent / surface / line look as before; the selected fill **slides**
/// between options. Selection notifies immediately so Appearance can update
/// in step with the gesture; pill motion is driven by a local controller so
/// parent rebuilds do not restart the slide.
class TimeItSegmented<T> extends StatefulWidget {
  const TimeItSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.expanded = true,
  });

  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;
  final bool expanded;

  static const Duration slideDuration = Duration(milliseconds: 340);
  /// Soft settle into the destination — less mechanical than easeInOut.
  static const Curve slideCurve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const double _height = 40;
  static const double _iconSize = 18;
  static const double _iconGap = 8;

  @override
  State<TimeItSegmented<T>> createState() => _TimeItSegmentedState<T>();
}

class _TimeItSegmentedState<T> extends State<TimeItSegmented<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;
  double _pillBegin = 0;
  double _pillEnd = 0;
  late int _labelIndex;
  bool _sliding = false;

  int _indexFromSelected() {
    final i = widget.segments
        .indexWhere((segment) => widget.selected.contains(segment.value));
    return i < 0 ? 0 : i;
  }

  double get _pillIndex {
    if (!_sliding && _controller.isDismissed) {
      return _labelIndex.toDouble();
    }
    return _pillBegin + (_pillEnd - _pillBegin) * _curved.value;
  }

  @override
  void initState() {
    super.initState();
    _labelIndex = _indexFromSelected();
    _pillBegin = _labelIndex.toDouble();
    _pillEnd = _pillBegin;
    _controller = AnimationController(
      vsync: this,
      duration: TimeItSegmented.slideDuration,
    )..addStatusListener((status) {
        if (status != AnimationStatus.completed || !mounted) return;
        setState(() {
          _sliding = false;
          _pillBegin = _pillEnd;
          _controller.value = 0;
        });
      });
    _curved = CurvedAnimation(
      parent: _controller,
      curve: TimeItSegmented.slideCurve,
    );
  }

  @override
  void didUpdateWidget(covariant TimeItSegmented<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sliding) return;
    final next = _indexFromSelected();
    if (next == _labelIndex) return;
    setState(() {
      _labelIndex = next;
      _pillBegin = next.toDouble();
      _pillEnd = _pillBegin;
      _controller.value = 0;
    });
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onSegmentTap(int index) {
    final segment = widget.segments[index];
    if (!segment.enabled || index == _labelIndex) return;

    final begin = _sliding ? _pillIndex : _labelIndex.toDouble();

    setState(() {
      _sliding = true;
      _labelIndex = index;
      _pillBegin = begin;
      _pillEnd = index.toDouble();
    });
    _controller.forward(from: 0);
    widget.onSelectionChanged({segment.value});
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.segments.isNotEmpty,
      'TimeItSegmented requires at least one segment.',
    );
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);

    final control = Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: TimeItRadius.control,
        side: BorderSide(color: colors.line, width: TimeItBorder.button),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: TimeItSegmented._height,
        width: widget.expanded ? double.infinity : null,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final count = widget.segments.length;
            final segmentWidth = constraints.maxWidth / count;

            return AnimatedBuilder(
              animation: _curved,
              builder: (context, _) {
                final pillIndex = _pillIndex;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Must be Positioned — a bare Transform in an expanding
                    // Stack gets tight full-size constraints, so SizedBox
                    // can't keep the pill to one segment (looks fully accent
                    // in Light).
                    Positioned(
                      left: segmentWidth * pillIndex,
                      top: 0,
                      bottom: 0,
                      width: segmentWidth,
                      child: ColoredBox(color: colors.accent),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < count; i++)
                          Expanded(
                            child: _Segment(
                              segment: widget.segments[i],
                              highlight: (1.0 - (pillIndex - i).abs())
                                  .clamp(0.0, 1.0),
                              selected: i == _labelIndex,
                              colors: colors,
                              onTap: widget.segments[i].enabled
                                  ? () => _onSegmentTap(i)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );

    if (!widget.expanded) return control;
    return SizedBox(width: double.infinity, child: control);
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.highlight,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final ButtonSegment<T> segment;
  final double highlight;
  final bool selected;
  final TimeItColorSemantic colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = Color.lerp(colors.fg, colors.onAccent, highlight)!;
    final content = IconTheme(
      data: IconThemeData(color: fg, size: TimeItSegmented._iconSize),
      child: DefaultTextStyle(
        style: TimeItTypography.subtitle.copyWith(color: fg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (segment.icon != null) segment.icon!,
            if (segment.icon != null && segment.label != null)
              const SizedBox(width: TimeItSegmented._iconGap),
            if (segment.label != null) segment.label!,
          ],
        ),
      ),
    );

    Widget child = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: SizedBox(
          height: TimeItSegmented._height,
          child: Center(child: content),
        ),
      ),
    );

    final tooltip = segment.tooltip;
    if (tooltip != null && tooltip.isNotEmpty) {
      child = Tooltip(message: tooltip, child: child);
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: child,
    );
  }
}
