import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/typography.dart';

/// List Row — Figma `List Row` / shipped Settings [_PrefSwitch] ListTile.
class TimeItListRow extends StatelessWidget {
  const TimeItListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: TimeItTypography.body.copyWith(color: colors.listRowTitle),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: TimeItTypography.subtitle
                  .copyWith(color: colors.listRowSubtitle),
            ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
