import 'package:doit_suite_ds/doit_suite_ds.dart';
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// ShopIt icons — Google Material Symbols from the Do-It Suite DS.
///
/// Prefer [DoItIcons] whenever Foundations already maps the role. ShopIt-only
/// glyphs that are not in the suite map yet stay on Material Symbols until
/// they are added to Foundations.
///
/// Settings uses the same filled Material Symbols gear as TimeIt and
/// MeasureIt. Draw it with fill 1; the rest of the suite stays at fill 0.
abstract final class ShopItIcons {
  /// Material Symbols fill axis for the settings gear.
  static const double settingsFill = 1;

  static const IconData add = DoItIcons.add;
  static const IconData remove = DoItIcons.remove;
  static const IconData close = DoItIcons.close;
  static const IconData settings = DoItIcons.settings;
  static const IconData edit = DoItIcons.edit;
  static const IconData delete = DoItIcons.delete;
  static const IconData deleteSweep = DoItIcons.deleteAll;
  static const IconData copy = DoItIcons.copy;
  static const IconData drag = DoItIcons.grip;
  static const IconData lightMode = DoItIcons.lightMode;
  static const IconData darkMode = DoItIcons.darkMode;
  static const IconData systemTheme = DoItIcons.monitor;
  static const IconData guide = DoItIcons.guide;
  static const IconData expandMore = DoItIcons.expandMore;
  static const IconData moreVert = DoItIcons.moreVert;
  static const IconData shoppingCart = DoItIcons.cart;
  /// Pantry role — not yet a Foundations `Icon /` name; same Symbols set.
  static const IconData pantry = Symbols.kitchen;
  static const IconData recipes = DoItIcons.guide;
  static const IconData newRecipe = DoItIcons.bookAdd;
  static const IconData search = DoItIcons.search;
  static const IconData history = DoItIcons.history;
  static const IconData newList = DoItIcons.listAdd;
  /// Uncheck-all — Foundations maps playlist_remove; ShopIt used remove_done.
  static const IconData uncheckAll = DoItIcons.uncheck;
  static const IconData check = DoItIcons.check;
  static const IconData checkCircle = DoItIcons.checkCircle;
  static const IconData radioUnchecked = DoItIcons.circle;
  static const IconData addCircle = DoItIcons.addCircle;
  static const IconData removeCircle = DoItIcons.removeCircle;
  static const IconData percent = DoItIcons.percent;
  static const IconData myLocation = DoItIcons.locate;
  static const IconData scan = DoItIcons.scan;
  static const IconData calendar = DoItIcons.calendar;
  static const IconData move = DoItIcons.move;
  static const IconData maximize = DoItIcons.maximize;
  static const IconData restore = DoItIcons.restore;
}
