import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/color_semantic.dart';
import '../tokens/icons.dart';
import '../tokens/typography.dart';
import 'icon_button.dart';
import 'phase.dart';

/// Phase Row — Figma `Phase Row` / shipped editor [_StepTile] pattern.
///
/// Drag handle · phase dot · label · Hepta duration · optional delete.
class TimeItPhaseRow extends StatelessWidget {
  const TimeItPhaseRow({
    super.key,
    required this.phase,
    this.label,
    required this.durationLabel,
    this.onPhaseTap,
    this.onDurationTap,
    this.onDelete,
    this.showDragHandle = true,
    this.dragIndex = 0,
    this.showDividerBelow = false,
  });

  final TimeItPhase phase;
  final String? label;
  final String durationLabel;
  final VoidCallback? onPhaseTap;
  final VoidCallback? onDurationTap;
  final VoidCallback? onDelete;
  final bool showDragHandle;

  /// Index for [ReorderableDragStartListener] when used in a reorderable list.
  final int dragIndex;
  final bool showDividerBelow;

  @override
  Widget build(BuildContext context) {
    final comps = TimeItColorComponent.of(Theme.of(context).brightness);
    final colors = TimeItColorSemantic.of(Theme.of(context).brightness);
    final title = label ?? phase.label;

    final handle = showDragHandle
        ? ReorderableDragStartListener(
            index: dragIndex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              child: Icon(TimeItIcons.dragHandle, color: colors.mute),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Icon(TimeItIcons.dragHandle, color: colors.mute),
          );

    return Material(
      color: colors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                handle,
                Expanded(
                  child: InkWell(
                    onTap: onPhaseTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        // App editor SoT: dot + label start-aligned, vertically centered.
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: phase.color(colors),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            title,
                            style: TimeItTypography.body.copyWith(
                              height: 1.1,
                              color: comps.phaseRowLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onDurationTap,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    // 8 between the duration text and the delete container
                    // (same 8 as the round header's icon gaps).
                    padding: EdgeInsets.fromLTRB(
                      12,
                      0,
                      onDelete != null ? 8 : 12,
                      0,
                    ),
                  ),
                  child: Text(
                    durationLabel,
                    style: TimeItTypography.meta.copyWith(
                      color: comps.phaseRowMeta,
                    ),
                  ),
                ),
                if (onDelete != null)
                  TimeItIconButton(
                    onPressed: onDelete,
                    icon: TimeItIcons.close,
                    compact: true,
                  ),
              ],
            ),
          ),
          if (showDividerBelow)
            Divider(height: 1, thickness: 1, color: colors.line),
        ],
      ),
    );
  }
}
