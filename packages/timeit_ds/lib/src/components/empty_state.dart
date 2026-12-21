import 'package:flutter/material.dart';

import '../brand/brand.dart';
import '../tokens/color_component.dart';
import '../tokens/size_component.dart';
import '../tokens/space.dart';
import '../tokens/typography.dart';
import 'button.dart';

/// Empty State — Figma `Empty State` / shipped Home empty.
///
/// Defaults to the TimeIt brand mark, Hepta headline, mute body, dual CTAs.
class TimeItEmptyState extends StatelessWidget {
  const TimeItEmptyState({
    super.key,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.leading,
    this.showBrandMark = true,
  });

  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Override the brand mark / illustration above the title.
  final Widget? leading;

  /// When [leading] is null, show [TimeItBrand.markColor] if true.
  final bool showBrandMark;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final hPad =
        landscape ? TimeItSize.emptyPadXLandscape : TimeItSize.emptyPadX;
    final vPad =
        landscape ? TimeItSize.emptyPadYLandscape : TimeItSize.emptyPadY;
    final markSize =
        landscape ? TimeItSize.emptyMarkLandscape : TimeItSize.emptyMark;
    final headline = landscape
        ? TimeItTypography.emptyHeadlineLandscape
        : TimeItTypography.emptyHeadline;
    final bodyStyle = landscape
        ? TimeItTypography.emptyBodyLandscape
        : TimeItTypography.emptyBody;

    final mark = leading ??
        (showBrandMark ? TimeItBrand.markColor(size: markSize) : null);

    final secondary = secondaryLabel == null
        ? null
        : TimeItButton(
            label: secondaryLabel!,
            onPressed: onSecondary,
            variant: TimeItButtonVariant.outlined,
            expanded: true,
          );

    final ctas = landscape && secondary != null
        ? Row(
            children: [
              Expanded(
                child: TimeItButton(
                  label: primaryLabel,
                  onPressed: onPrimary,
                  expanded: true,
                ),
              ),
              const SizedBox(width: TimeItSpace.s3),
              Expanded(child: secondary),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TimeItButton(
                label: primaryLabel,
                onPressed: onPrimary,
                expanded: true,
              ),
              if (secondary != null) ...[
                const SizedBox(height: TimeItSpace.s3),
                secondary,
              ],
            ],
          );

    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mark != null) ...[
            mark,
            SizedBox(height: landscape ? TimeItSpace.s3 : TimeItSpace.s5 - 2),
          ],
          Text(
            title,
            textAlign: TextAlign.center,
            style: headline.copyWith(color: colors.emptyTitle),
          ),
          SizedBox(height: landscape ? TimeItSpace.s1 + 2 : TimeItSpace.s2 + 2),
          Text(
            body,
            textAlign: TextAlign.center,
            style: bodyStyle.copyWith(color: colors.emptyBody),
          ),
          SizedBox(
            height: landscape
                ? TimeItSpace.s5 - 2
                : TimeItSize.emptyGap + TimeItSpace.s3,
          ),
          ctas,
        ],
      ),
    );

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
            child: Center(child: content),
          ),
        ),
      ],
    );
  }
}
