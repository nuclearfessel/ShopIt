import 'package:flutter/material.dart';

import '../app/form_factor.dart';

/// True when Pantry and Recipes editors should open as a stacked full page:
/// every phone window, and a portrait window on a tablet or desktop.
bool editorUsesPageLayout(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return isPhoneSize(size) || size.height > size.width;
}

/// Pushes a full-screen editor page. [page] must pop with the result.
Future<T?> pushPhoneEditorPage<T>(BuildContext context, Widget page) {
  return Navigator.of(
    context,
  ).push<T>(MaterialPageRoute<T>(fullscreenDialog: true, builder: (_) => page));
}
