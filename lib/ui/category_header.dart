import 'package:flutter/material.dart';

import 'category_color.dart';
import 'tip.dart';

/// Outer inset shared by category headers and the rows under them.
const categoryHeaderInset = 16.0;

/// Colour bar width on a category header.
const categoryHeaderBarWidth = 4.0;

/// Left edge of a category name, and of the item labels under that category.
/// Shopping names sit here after the checkbox and its gap.
const categoryLabelInset = 60.0;

/// Gap between the colour bar and the category name.
const categoryHeaderBarGap =
    categoryLabelInset - categoryHeaderInset - categoryHeaderBarWidth;

/// A category's header on a list: a colour bar and the name in capitals. Tap it
/// (when [onTap] is given) to change the category's colour.
class CategoryHeader extends StatelessWidget {
  const CategoryHeader(this.text, {super.key, this.color, this.onTap});

  final String text;

  /// The category's chosen colour; null means the automatic one.
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? automaticCategoryColor(text, theme.brightness);
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(
        categoryHeaderInset,
        14,
        categoryHeaderInset,
        4,
      ),
      child: Row(
        children: [
          Container(width: categoryHeaderBarWidth, height: 22, color: accent),
          const SizedBox(width: categoryHeaderBarGap),
          Expanded(
            child: Text(
              text.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: accent,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Tip(
      'Change the color of "$text"',
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
