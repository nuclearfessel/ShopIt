import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';
import 'overlays.dart';

/// Text Link — Figma `Text Link`.
///
/// Work/accent-colored text action (guide external links).
class TimeItTextLink extends StatelessWidget {
  const TimeItTextLink({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: colors.link,
          disabledForegroundColor: colors.mute,
          padding: EdgeInsets.symmetric(
            horizontal: TimeItSize.linkPaddingX,
            vertical: TimeItSize.linkPaddingY,
          ),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: TimeItTypography.body.copyWith(
            fontWeight: TimeItTypography.weightMedium,
            color: colors.link,
          ),
        ).copyWith(overlayColor: TimeItOverlays.forSurface(colors)),
        child: Text(label),
      ),
    );
  }
}
