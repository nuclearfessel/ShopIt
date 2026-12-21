import 'package:flutter/material.dart';

import '../tokens/color_component.dart';
import '../tokens/color_semantic.dart';
import '../tokens/typography.dart';

/// Snackbar — matches shipped app ([SnackBarThemeData] + plain [SnackBar]).
///
/// Surface fill + body label. Fixed (not floating) — same as editor/guide.
abstract final class TimeItSnackbar {
  static SnackBar build({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = TimeItColorComponent.of(Theme.of(context).brightness);
    final semantic = TimeItColorSemantic.of(Theme.of(context).brightness);

    return SnackBar(
      backgroundColor: colors.snackbarBackground,
      content: Text(
        message,
        style: TimeItTypography.body.copyWith(color: colors.snackbarLabel),
      ),
      action: actionLabel == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: semantic.accent,
              onPressed: onAction ?? () {},
            ),
    );
  }

  static void show({
    required BuildContext context,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      build(
        context: context,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }
}
