import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/icons.dart';
import '../tokens/size_component.dart';
import '../tokens/space.dart';
import '../tokens/typography.dart';
import 'icon_button.dart';

/// App Bar — Figma `App Bar` (flat, Hepta title, semantic bg).
class TimeItAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TimeItAppBar({
    super.key,
    this.title = '',
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  /// Plain string title (Hepta). Ignored when [titleWidget] is set.
  final String title;

  /// Custom title row (e.g. brand mark + name). Takes precedence over [title].
  final Widget? titleWidget;

  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(TimeItSize.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    // Flutter's implicit back arrow is a classic Material Icon; use the
    // Material Symbols arrow so every glyph shares one visual language.
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final lead = leading ??
        (canPop
            ? Padding(
                padding: const EdgeInsets.only(left: TimeItSpace.insetScreen),
                child: TimeItIconButton(
                  tooltip: 'Back',
                  icon: TimeItIcons.arrowBack,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              )
            : null);
    return AppBar(
      title: titleWidget ?? Text(title),
      automaticallyImplyLeading: false,
      leading: lead,
      leadingWidth: lead == null
          ? null
          : TimeItSpace.insetScreen + TimeItSize.iconButton,
      actions: actions,
      // Trailing action container sits on the screen inset (16), the same
      // edge as the cards below it.
      actionsPadding: const EdgeInsets.only(right: TimeItSpace.insetScreen),
      centerTitle: centerTitle,
      backgroundColor: colors.bg,
      foregroundColor: colors.fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TimeItTypography.header.copyWith(color: colors.fg),
      iconTheme: IconThemeData(color: colors.fg),
      actionsIconTheme: IconThemeData(color: colors.fg),
    );
  }
}
