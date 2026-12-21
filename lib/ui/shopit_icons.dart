import 'package:doit_suite_ds/doit_suite_ds.dart';
import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// ShopIt icons — Google Material Symbols from the Do-It Suite DS.
///
/// Roles that already have a [DoItIcons] entry use that entry. ShopIt-only
/// glyphs stay on the same Material Symbols set until the suite map lands
/// those names on GitHub.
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
  static const IconData deleteSweep = Symbols.delete_sweep;
  static const IconData copy = DoItIcons.copy;
  static const IconData drag = Symbols.drag_indicator;
  static const IconData lightMode = DoItIcons.lightMode;
  static const IconData darkMode = DoItIcons.darkMode;
  static const IconData systemTheme = Symbols.desktop_windows;
  static const IconData guide = DoItIcons.guide;
  static const IconData expandMore = DoItIcons.expandMore;
  static const IconData moreVert = DoItIcons.moreVert;
  static const IconData shoppingCart = Symbols.shopping_cart;
  static const IconData pantry = Symbols.kitchen;
  static const IconData recipes = DoItIcons.guide;
  static const IconData newRecipe = Symbols.library_add;
  static const IconData search = Symbols.search;
  static const IconData history = Symbols.history;
  static const IconData newList = Symbols.playlist_add;
  static const IconData uncheckAll = Symbols.remove_done;
  static const IconData check = Symbols.check;
  static const IconData checkCircle = Symbols.check_circle;
  static const IconData radioUnchecked = Symbols.radio_button_unchecked;
  static const IconData addCircle = Symbols.add_circle;
  static const IconData removeCircle = Symbols.remove_circle;
  static const IconData percent = Symbols.percent;
  static const IconData myLocation = Symbols.my_location;
  static const IconData scan = Symbols.barcode_scanner;
  static const IconData calendar = Symbols.calendar_today;
  static const IconData move = Symbols.drive_file_move;
  static const IconData maximize = Symbols.crop_square;
  static const IconData restore = Symbols.filter_none;
}
