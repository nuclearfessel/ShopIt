import 'package:flutter/material.dart';

import '../tokens/border.dart';
import '../tokens/color_component.dart';
import '../tokens/icons.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/space.dart';
import '../tokens/typography.dart';

/// Dropdown — Figma `Dropdown` / shipped Settings tone picker ([DropdownMenu]).
class TimeItDropdown<T> extends StatelessWidget {
  const TimeItDropdown({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabel,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final T value;
  final List<T> items;
  final ValueChanged<T>? onChanged;
  final String Function(T value)? itemLabel;
  final bool enabled;

  String _label(T item) => itemLabel?.call(item) ?? item.toString();

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    final titleColor = enabled ? colors.dropdownLabel : colors.listRowSubtitle;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: TimeItTypography.body.copyWith(color: titleColor)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TimeItTypography.subtitle.copyWith(
                color: colors.listRowSubtitle,
              ),
            ),
          ],
          const SizedBox(height: TimeItSpace.gapDefault),
          DropdownMenu<T>(
            key: ValueKey('$title-${_label(value)}'),
            initialSelection: value,
            enabled: enabled,
            expandedInsets: EdgeInsets.zero,
            // Default arrows are classic Material Icons; use Symbols.
            trailingIcon: Icon(
              TimeItIcons.expandMore,
              color: colors.dropdownLabel,
            ),
            selectedTrailingIcon: Transform.rotate(
              angle: 3.141592653589793,
              child: Icon(TimeItIcons.expandMore, color: colors.dropdownLabel),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: TimeItRadius.control),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: TimeItSize.fieldPaddingX,
                vertical: 10,
              ),
            ),
            textStyle: TimeItTypography.dropdown.copyWith(
              color: colors.dropdownLabel,
              fontSize: TimeItSize.dropdownLabelSize,
            ),
            menuStyle: MenuStyle(
              backgroundColor: WidgetStatePropertyAll(
                colors.dropdownBackground,
              ),
              surfaceTintColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
              elevation: const WidgetStatePropertyAll(0),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(vertical: TimeItSize.menuPaddingY),
              ),
              maximumSize: const WidgetStatePropertyAll(
                Size(double.infinity, TimeItSize.menuMaxHeight),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(TimeItSize.menuRadius),
                  side: BorderSide(
                    color: colors.dropdownBorder,
                    width: TimeItBorder.dropdown,
                  ),
                ),
              ),
            ),
            dropdownMenuEntries: [
              for (final item in items)
                DropdownMenuEntry<T>(
                  value: item,
                  label: _label(item),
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
                      TimeItTypography.dropdownMenu.copyWith(
                        color: colors.dropdownLabel,
                        fontSize: TimeItSize.dropdownLabelSize,
                      ),
                    ),
                    alignment: Alignment.centerLeft,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
            ],
            onSelected: enabled
                ? (next) {
                    if (next == null) return;
                    onChanged?.call(next);
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
