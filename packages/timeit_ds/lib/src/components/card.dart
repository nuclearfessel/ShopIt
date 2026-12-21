import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';

enum TimeItCardVariant { surface, grouped }

/// Card — Figma `Card / Surface` and `Card / Grouped`.
class TimeItCard extends StatelessWidget {
  const TimeItCard({
    super.key,
    required this.child,
    this.variant = TimeItCardVariant.surface,
    this.onTap,
    this.padding,
    this.margin,
  });

  final Widget child;
  final TimeItCardVariant variant;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final bg = variant == TimeItCardVariant.grouped
        ? colors.surfaceElevated
        : colors.surface;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TimeItSize.cardRadius),
      side: BorderSide(color: colors.line, width: TimeItBorder.card),
    );

    final content = Padding(
      padding: padding ?? const EdgeInsets.all(TimeItSize.cardPadding),
      child: child,
    );

    final card = Material(
      color: bg,
      elevation: 0,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, customBorder: shape, child: content),
    );

    if (margin == null) return card;
    return Padding(padding: margin!, child: card);
  }
}
