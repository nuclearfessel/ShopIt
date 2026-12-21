import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/radius.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';

/// Bottom Sheet — Figma `Bottom Sheet` / shipped Home new-timer sheet.
///
/// Handle + optional title + body. Present with [show] or host [showModalBottomSheet].
class TimeItBottomSheet extends StatelessWidget {
  const TimeItBottomSheet({
    super.key,
    this.title,
    required this.child,
  });

  /// When null, matches Home new-timer sheet (handle + options only).
  final String? title;
  final Widget child;

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget child,
  }) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: colors.sheetBackground,
      barrierColor: colors.sheetScrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TimeItSize.sheetRadius),
        ),
      ),
      builder: (context) => TimeItBottomSheet(title: title, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);

    return SafeArea(
      top: false,
      child: Padding(
        // Matches Home new-timer sheet padding.
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: TimeItSize.sheetHandleWidth,
                height: TimeItSize.sheetHandleHeight,
                decoration: BoxDecoration(
                  color: colors.sheetHandle,
                  borderRadius: TimeItRadius.control,
                ),
              ),
            ),
            if (title != null) ...[
              SizedBox(height: TimeItSize.sheetGap + 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  title!,
                  style: TimeItTypography.header.copyWith(
                    color: colors.sheetTitle,
                  ),
                ),
              ),
            ],
            SizedBox(height: title == null ? 16 : TimeItSize.sheetGap),
            child,
          ],
        ),
      ),
    );
  }
}
