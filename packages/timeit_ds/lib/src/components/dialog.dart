import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/size_component.dart';
import '../tokens/typography.dart';
import 'button.dart';

/// Dialog — Figma `Dialog` / shipped Home delete confirm.
///
/// Both actions are compact text buttons (app pattern — no filled confirm).
class TimeItDialog extends StatelessWidget {
  const TimeItDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.onConfirm,
    this.onCancel,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String body,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
  }) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    return showDialog<bool>(
      context: context,
      barrierColor: colors.dialogScrim,
      builder: (context) => TimeItDialog(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        onCancel: () => Navigator.of(context).pop(false),
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);

    return AlertDialog(
      backgroundColor: colors.dialogBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TimeItSize.dialogRadius),
      ),
      title: Text(
        title,
        style: TimeItTypography.header.copyWith(color: colors.dialogTitle),
      ),
      content: Text(
        body,
        style: TimeItTypography.body.copyWith(
          fontSize: 14,
          color: colors.dialogBody,
        ),
      ),
      actions: [
        TimeItButton(
          label: cancelLabel,
          variant: TimeItButtonVariant.text,
          compact: true,
          onPressed: onCancel ?? () => Navigator.of(context).pop(false),
        ),
        TimeItButton(
          label: confirmLabel,
          variant: TimeItButtonVariant.text,
          compact: true,
          onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
