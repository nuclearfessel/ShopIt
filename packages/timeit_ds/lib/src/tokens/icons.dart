import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// TimeIt icons — Google Material Symbols (weight ~300).
///
/// Flutter uses the **Outlined** family (`Symbols.*`). Figma Foundations uses
/// **Sharp** for the same ligatures — Outlined is not installed in the local
/// Figma font set; Sharp keeps square terminals (unlike Rounded).
///
/// ## Foundations → code map
/// Figma Foundations publishes `Icon / {name}` components (Iconography page).
/// Components + Product user flow should **instance those**, not draw raw
/// glyphs. Code does **not** add one Flutter widget per icon — that would be
/// false drift. Instead map the same names here to [Symbols]:
///
/// | Foundations component | TimeItIcons | Symbols ligature |
/// | --- | --- | --- |
/// | Icon / add | [add] | add |
/// | Icon / remove | [remove] | remove |
/// | Icon / close | [close] | close |
/// | Icon / settings | [settings] | settings |
/// | Icon / edit | [edit] | edit |
/// | Icon / delete | [delete] | delete |
/// | Icon / copy | [copy] | content_copy |
/// | Icon / drag | [dragHandle] | drag_handle |
/// | Icon / light_mode | [lightMode] | light_mode |
/// | Icon / dark_mode | [darkMode] | dark_mode |
/// | Icon / guide | [guide] | menu_book |
/// | Icon / arrow_back | [arrowBack] | arrow_back |
/// | Icon / expand_more | [expandMore] | expand_more |
/// | Icon / chevron_right | [chevronRight] | chevron_right |
/// | Icon / more_horiz | [moreHoriz] | more_horiz |
/// | Icon / more_vert | [moreVert] | more_vert (timer card menu, weight 700) |
/// | Icon / play | [play] | play_arrow |
/// | Icon / pause | [pause] | pause |
/// | Icon / skip | [skip] | skip_next |
///
/// Prefer these over Flutter [Icons] (classic Material Icons). Default stroke
/// weight in [TimeItTheme] / [AppTheme] is 300.
///
/// Every glyph in the app must come from here (Material Symbols). Do not use
/// Flutter's implicit back arrow or dropdown arrow (classic Material Icons) —
/// [TimeItAppBar] and [TimeItDropdown] supply Symbols versions.
abstract final class TimeItIcons {
  static const IconData add = Symbols.add;
  static const IconData remove = Symbols.remove;
  static const IconData close = Symbols.close;
  static const IconData settings = Symbols.settings;
  static const IconData edit = Symbols.edit;
  static const IconData delete = Symbols.delete;
  static const IconData copy = Symbols.content_copy;
  static const IconData dragHandle = Symbols.drag_handle;
  static const IconData lightMode = Symbols.light_mode;
  static const IconData darkMode = Symbols.dark_mode;
  static const IconData guide = Symbols.menu_book;
  static const IconData arrowBack = Symbols.arrow_back;
  static const IconData expandMore = Symbols.expand_more;
  static const IconData chevronRight = Symbols.chevron_right;
  static const IconData moreHoriz = Symbols.more_horiz;
  static const IconData moreVert = Symbols.more_vert;

  /// Foundations also documents these run glyphs (app run chrome is text today).
  static const IconData play = Symbols.play_arrow;
  static const IconData pause = Symbols.pause;
  static const IconData skip = Symbols.skip_next;
}
