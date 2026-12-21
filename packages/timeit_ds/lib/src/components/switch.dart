import 'package:flutter/material.dart';

import '../tokens/color_semantic.dart';
import '../tokens/size_component.dart';

/// Switch — Figma `Switch` (State=On / Off).
///
/// 52×32 track; On fill = accent, Off fill = line; chrome (white) thumb.
class TimeItSwitch extends StatelessWidget {
  const TimeItSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    return SizedBox(
      width: TimeItSize.switchWidth,
      height: TimeItSize.switchHeight,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Switch(
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          thumbColor: WidgetStateProperty.resolveWith((states) {
            return TimeItColorSemantic.onChrome;
          }),
          trackColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colors.accent;
            }
            return colors.line;
          }),
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return colors.pressOnSurface;
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return colors.hoverOnSurface;
            }
            return Colors.transparent;
          }),
        ),
      ),
    );
  }
}
