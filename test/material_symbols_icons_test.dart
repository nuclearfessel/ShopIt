import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/app/app.dart';
import 'package:shopped/ui/shopit_icons.dart';

void main() {
  test('ShopIt icons are Google Material Symbols', () {
    const icons = <IconData>[
      ShopItIcons.add,
      ShopItIcons.remove,
      ShopItIcons.close,
      ShopItIcons.settings,
      ShopItIcons.edit,
      ShopItIcons.delete,
      ShopItIcons.deleteSweep,
      ShopItIcons.copy,
      ShopItIcons.drag,
      ShopItIcons.lightMode,
      ShopItIcons.darkMode,
      ShopItIcons.systemTheme,
      ShopItIcons.guide,
      ShopItIcons.expandMore,
      ShopItIcons.moreVert,
      ShopItIcons.shoppingCart,
      ShopItIcons.pantry,
      ShopItIcons.recipes,
      ShopItIcons.newRecipe,
      ShopItIcons.search,
      ShopItIcons.history,
      ShopItIcons.newList,
      ShopItIcons.uncheckAll,
      ShopItIcons.check,
      ShopItIcons.checkCircle,
      ShopItIcons.radioUnchecked,
      ShopItIcons.addCircle,
      ShopItIcons.removeCircle,
      ShopItIcons.percent,
      ShopItIcons.myLocation,
      ShopItIcons.scan,
      ShopItIcons.calendar,
      ShopItIcons.move,
      ShopItIcons.maximize,
      ShopItIcons.restore,
    ];
    for (final icon in icons) {
      expect(
        icon.fontFamily,
        contains('MaterialSymbols'),
        reason: icon.toString(),
      );
    }
  });

  test('settings uses the filled Material Symbols gear', () {
    expect(ShopItIcons.settingsFill, 1);
  });

  test('app theme draws Material Symbols at weight 300', () {
    for (final brightness in Brightness.values) {
      final theme = shoppedTheme(brightness);
      expect(theme.iconTheme.weight, 300);
      expect(theme.iconTheme.fill, 0);
      expect(theme.appBarTheme.iconTheme?.weight, 300);
      expect(theme.navigationRailTheme.selectedIconTheme?.weight, 300);
    }
  });

  test('lib UI code uses Material Symbols, not Keyline or classic Icons', () {
    final keyline = <String>[];
    final classic = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      if (text.contains('Keyline') || text.contains('keyline')) {
        keyline.add(f.path);
      }
      if (RegExp(r'\bIcons\.\w+').hasMatch(text)) classic.add(f.path);
    }
    expect(keyline, isEmpty);
    expect(classic, isEmpty);
  });
}
