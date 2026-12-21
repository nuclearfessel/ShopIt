import 'package:flutter/material.dart';
import 'package:timeit_ds/timeit_ds.dart';

import 'keyline/keyline_icon.dart';
import 'tip.dart';

/// One choice in a [ChoiceField].
class Choice<T> {
  const Choice(this.value, this.label);

  final T value;
  final String label;
}

/// A pull-down that opens a card of rows, styled like the item suggestions
/// under the add bar (same card color and shape, same row density, selected
/// row in bold with a check) instead of Material's stock dropdown.
///
/// With a [decoration] it looks like a text field; without one it is a plain
/// row, for use directly on a screen.
class ChoiceField<T> extends StatefulWidget {
  const ChoiceField({
    super.key,
    required this.choices,
    required this.value,
    required this.onChanged,
    this.decoration,
    this.textStyle,
    this.inset = 12,
  });

  final List<Choice<T>> choices;
  final T? value;
  final ValueChanged<T> onChanged;
  final InputDecoration? decoration;
  final TextStyle? textStyle;

  /// Space between the edge and the text/chevron of the plain (undecorated)
  /// variant, so it lines up with neighbouring fields.
  final double inset;

  @override
  State<ChoiceField<T>> createState() => _ChoiceFieldState<T>();
}

class _ChoiceFieldState<T> extends State<ChoiceField<T>> {
  final _fieldKey = GlobalKey();

  // Measured when the menu opens (a LayoutBuilder would break inside dialogs,
  // which ask their contents for intrinsic sizes).
  double _width = 280;

  List<Choice<T>> get choices => widget.choices;
  T? get value => widget.value;
  InputDecoration? get decoration => widget.decoration;

  TextStyle _labelStyle(ThemeData theme) {
    final base =
        widget.textStyle ??
        theme.dropdownMenuTheme.textStyle ??
        TimeItTypography.dropdown.copyWith(
          color: theme.colorScheme.onSurface,
          fontSize: TimeItSize.dropdownLabelSize,
        );
    return base.copyWith(fontSize: TimeItSize.dropdownLabelSize);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = choices.where((c) => c.value == value).firstOrNull;
    final style = _labelStyle(theme);

    final width = _width;
    return KeyedSubtree(
      key: _fieldKey,
      child: Builder(
        builder: (context) {
          return MenuAnchor(
            crossAxisUnconstrained: false,
            style: MenuStyle(
              backgroundColor: WidgetStatePropertyAll(
                scheme.surfaceContainerLow,
              ),
              surfaceTintColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              elevation: const WidgetStatePropertyAll(0),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(vertical: TimeItSize.menuPaddingY),
              ),
              minimumSize: WidgetStatePropertyAll(Size(width, 0)),
              maximumSize: WidgetStatePropertyAll(
                Size(width, TimeItSize.menuMaxHeight),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TimeItSize.menuRadius),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
              ),
            ),
            menuChildren: [
              for (final c in choices)
                MenuItemButton(
                  style: ButtonStyle(
                    minimumSize: const WidgetStatePropertyAll(
                      Size(0, TimeItSize.menuItemHeight),
                    ),
                    maximumSize: const WidgetStatePropertyAll(
                      Size(double.infinity, TimeItSize.menuItemHeight),
                    ),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(
                        horizontal: TimeItSize.menuItemPaddingX,
                        vertical: TimeItSize.menuItemPaddingY,
                      ),
                    ),
                    textStyle: WidgetStatePropertyAll(
                      style.copyWith(
                        fontWeight: c.value == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                        height: TimeItTypography.lineTight,
                      ),
                    ),
                    foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
                    alignment: Alignment.centerLeft,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  trailingIcon: c.value == value
                      ? KeylineIcon(
                          KeylineIcons.check,
                          size: TimeItSize.iconNav,
                          color: scheme.primary,
                        )
                      : null,
                  onPressed: () {
                    if (!mounted) return;
                    widget.onChanged(c.value);
                  },
                  child: SizedBox(
                    width: width - 32 - (c.value == value ? 40 : 0),
                    child: Tip(
                      'Choose "${c.label.isEmpty ? 'No unit' : c.label}"',
                      child: Text(
                        c.label.isEmpty ? ' ' : c.label,
                        overflow: TextOverflow.ellipsis,
                        style: style.copyWith(
                          fontWeight: c.value == value
                              ? FontWeight.w600
                              : FontWeight.w400,
                          height: TimeItTypography.lineTight,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            builder: (context, controller, _) {
              final label = Text(
                selected?.label ?? '',
                overflow: TextOverflow.ellipsis,
                style: style,
              );
              final chevron = KeylineIcon(
                KeylineIcons.chevronDown,
                color: scheme.onSurfaceVariant,
              );
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  if (controller.isOpen) return controller.close();
                  final size = _fieldKey.currentContext?.size;
                  if (size != null && size.width != _width) {
                    setState(() => _width = size.width);
                  }
                  controller.open();
                },
                child: decoration == null
                    ? Padding(
                        // Inset from the edges; callers pass the column they line up with.
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.inset,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: label),
                            chevron,
                          ],
                        ),
                      )
                    : InputDecorator(
                        decoration: decoration!.copyWith(suffixIcon: chevron),
                        isEmpty: selected == null,
                        child: label,
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
