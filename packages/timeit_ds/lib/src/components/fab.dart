import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/icons.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';

/// FAB / Extended — Figma `FAB / Extended`.
///
/// Home floating create action when the timer list is non-empty.
class TimeItFabExtended extends StatelessWidget {
  const TimeItFabExtended({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = TimeItIcons.add,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: colors.accent,
      foregroundColor: colors.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: TimeItRadius.control),
      extendedPadding: const EdgeInsets.symmetric(
        horizontal: TimeItSize.fabPaddingX,
      ),
      extendedIconLabelSpacing: TimeItSize.fabGap,
      icon: Icon(icon, weight: 300),
      label: Text(
        label,
        style: TimeItTypography.button.copyWith(
          fontWeight: TimeItTypography.weightBold,
          color: colors.onAccent,
        ),
      ),
    );
  }
}
