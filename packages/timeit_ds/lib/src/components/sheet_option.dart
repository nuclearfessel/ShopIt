import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/space.dart';
import '../tokens/typography.dart';
import 'card.dart';

/// Sheet Option — Figma `Sheet Option` / shipped new-timer sheet row.
class TimeItSheetOption extends StatelessWidget {
  const TimeItSheetOption({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);

    // Always fill the sheet row — parent Columns often default to center/hug.
    return SizedBox(
      width: double.infinity,
      child: TimeItCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TimeItTypography.sheetTitle.copyWith(
                color: colors.sheetOptionTitle,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: TimeItSpace.s1 + 2),
              Text(
                subtitle!,
                style: TimeItTypography.subtitle.copyWith(
                  color: colors.sheetOptionSubtitle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
