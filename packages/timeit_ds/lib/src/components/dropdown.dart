import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/icons.dart';
import '../tokens/radius.dart';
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
          Text(
            title,
            style: TimeItTypography.body.copyWith(color: titleColor),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TimeItTypography.subtitle
                  .copyWith(color: colors.listRowSubtitle),
            ),
          ],
          const SizedBox(height: TimeItSpace.gapDefault),
          DropdownMenu<T>(
            key: ValueKey('$title-${_label(value)}'),
            initialSelection: value,
            enabled: enabled,
            expandedInsets: EdgeInsets.zero,
            // Default arrows are classic Material Icons; use Symbols.
            trailingIcon: Icon(TimeItIcons.expandMore, color: colors.dropdownLabel),
            selectedTrailingIcon: Transform.rotate(
              angle: 3.141592653589793,
              child: Icon(TimeItIcons.expandMore, color: colors.dropdownLabel),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: TimeItRadius.control),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            textStyle: TimeItTypography.body.copyWith(
              color: colors.dropdownLabel,
            ),
            dropdownMenuEntries: [
              for (final item in items)
                DropdownMenuEntry<T>(value: item, label: _label(item)),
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
