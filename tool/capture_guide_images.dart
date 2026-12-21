import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopped/app/app.dart';
import 'package:shopped/data/database.dart';
import 'package:shopped/ui/shopit_icons.dart';

import '../test/support/harness.dart';

final _shotTime = DateTime(2026, 1, 1);

/// One-shot: `flutter test tool/capture_guide_images.dart`
///
/// Writes the icons and screens used by docs/usage.md. Icons match the app
/// dark theme: Do-It Suite vermilion on a transparent background.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadDoItFonts();
  });

  testWidgets('capture guide icons and screens', (tester) async {
    final iconDir = Directory('docs/icons')..createSync(recursive: true);
    final shotDir = Directory('docs/screenshots')..createSync(recursive: true);

    const icons = <String, IconData>{
      'shopping': ShopItIcons.shoppingCart,
      'pantry': ShopItIcons.pantry,
      'recipes': ShopItIcons.recipes,
      'scan': ShopItIcons.scan,
      'settings': ShopItIcons.settings,
      'more': ShopItIcons.moreVert,
      'search': ShopItIcons.search,
      'pen': ShopItIcons.edit,
      'history': ShopItIcons.history,
      'plus': ShopItIcons.add,
      'uncheck': ShopItIcons.uncheckAll,
      'delete': ShopItIcons.deleteSweep,
      'bin': ShopItIcons.delete,
      'new-list': ShopItIcons.newList,
      'sun': ShopItIcons.lightMode,
      'moon': ShopItIcons.darkMode,
      'monitor': ShopItIcons.systemTheme,
      'tax': ShopItIcons.percent,
      'locate': ShopItIcons.myLocation,
    };

    for (final entry in icons.entries) {
      final bytes = await _pngOf(
        tester,
        width: 48,
        height: 48,
        child: Material(
          type: MaterialType.transparency,
          child: IconTheme(
            data: const IconThemeData(
              size: 32,
              color: iconOnDark,
              weight: 300,
              fill: 0,
            ),
            child: Center(
              child: Icon(
                entry.value,
                size: 32,
                color: iconOnDark,
                fill: entry.key == 'settings' ? ShopItIcons.settingsFill : 0,
              ),
            ),
          ),
        ),
      );
      await _write(tester, File('${iconDir.path}/${entry.key}.png'), bytes);
    }

    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final lists = [fakeList('l1', 'Groceries')];
    final items = [
      fakeItem('a', 'Bananas', category: 'Produce', price: 1.29),
      fakeItem('b', 'Bread', category: 'Bakery', price: 3.49),
      fakeItem('c', 'Milk', category: 'Dairy & Eggs', price: 4.19),
      fakeItem(
        'd',
        'Eggs',
        category: 'Dairy & Eggs',
        price: 3.99,
        checked: true,
      ),
    ];

    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final searchKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 1100,
      height: 760,
      lists: lists,
      items: items,
      pantry: [fakePantryItem('p', 'Yogurt')],
      history: [fakeHistory('h1', 'Oat milk', category: 'Dairy & Eggs')],
      themeMode: ThemeMode.dark,
      boundary: searchKey,
    );
    await tester.enterText(find.byType(TextField).first, 'mi');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _write(
      tester,
      File('${shotDir.path}/search.png'),
      await _boundaryPng(tester, searchKey),
    );

    final menuKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 1100,
      height: 820,
      lists: lists,
      items: items,
      themeMode: ThemeMode.dark,
      boundary: menuKey,
    );
    await tester.tap(find.byTooltip('List options'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/menu.png'),
      await _boundaryPng(tester, menuKey),
    );

    final pantryKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 1100,
      height: 760,
      lists: lists,
      items: items,
      pantry: [
        fakePantryItem(
          'a',
          'Yogurt',
          expiryDate: start.add(const Duration(days: 2)),
        ),
        fakePantryItem(
          'b',
          'Milk',
          expiryDate: start.subtract(const Duration(days: 1)),
        ),
      ],
      themeMode: ThemeMode.dark,
      boundary: pantryKey,
    );
    await tester.tap(find.byTooltip('Go to Pantry'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/pantry.png'),
      await _boundaryPng(tester, pantryKey),
    );

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final pantryAddKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 390,
      height: 844,
      lists: lists,
      items: items,
      pantry: [fakePantryItem('a', 'Yogurt')],
      themeMode: ThemeMode.dark,
      boundary: pantryAddKey,
    );
    await tester.tap(find.byTooltip('Go to Pantry'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add pantry item'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/pantry-add.png'),
      await _boundaryPng(tester, pantryAddKey),
    );

    final pantryEditKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 390,
      height: 844,
      lists: lists,
      items: items,
      pantry: [
        fakePantryItem(
          'a',
          'Yogurt',
          expiryDate: start.add(const Duration(days: 2)),
        ),
      ],
      themeMode: ThemeMode.dark,
      boundary: pantryEditKey,
    );
    await tester.tap(find.byTooltip('Go to Pantry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/pantry-edit.png'),
      await _boundaryPng(tester, pantryEditKey),
    );

    final recipes = [
      Recipe(
        id: 'r1',
        updatedAt: _shotTime,
        name: 'Pasta',
        servings: 4,
        note: '',
      ),
      Recipe(
        id: 'r2',
        updatedAt: _shotTime,
        name: 'Tomato soup',
        servings: 2,
        note: '',
      ),
    ];
    final ingredients = [
      RecipeIngredient(
        id: 'i1',
        updatedAt: _shotTime,
        recipeId: 'r1',
        name: 'Onions',
        quantity: 1,
        unit: '',
        category: 'Produce',
        sortOrder: 0,
      ),
      RecipeIngredient(
        id: 'i2',
        updatedAt: _shotTime,
        recipeId: 'r1',
        name: 'Milk',
        quantity: 2,
        unit: 'cups',
        category: 'Dairy & Eggs',
        sortOrder: 1,
      ),
    ];

    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final recipesKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 1100,
      height: 760,
      lists: lists,
      items: items,
      recipes: recipes,
      recipeIngredients: ingredients,
      themeMode: ThemeMode.dark,
      boundary: recipesKey,
    );
    await tester.tap(find.byTooltip('Go to Recipes'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/recipes.png'),
      await _boundaryPng(tester, recipesKey),
    );

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final recipeEditKey = GlobalKey();
    await pumpShopped(
      tester,
      width: 390,
      height: 844,
      lists: lists,
      items: items,
      recipes: recipes,
      recipeIngredients: ingredients,
      themeMode: ThemeMode.dark,
      boundary: recipeEditKey,
    );
    await tester.tap(find.byTooltip('Go to Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    await _write(
      tester,
      File('${shotDir.path}/recipe-edit.png'),
      await _boundaryPng(tester, recipeEditKey),
    );
    debugDefaultTargetPlatformOverride = null;
  });
}

Future<Uint8List> _pngOf(
  WidgetTester tester, {
  required double width,
  required double height,
  required Widget child,
}) async {
  final key = GlobalKey();
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
  return _boundaryPng(tester, key, pixelRatio: 2);
}

Future<Uint8List> _boundaryPng(
  WidgetTester tester,
  GlobalKey key, {
  double pixelRatio = 2,
}) async {
  final bytes = await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

Future<void> _write(WidgetTester tester, File file, Uint8List bytes) async {
  final temp = File('${file.path}.part');
  await tester.runAsync(() async {
    await temp.writeAsBytes(bytes, flush: true);
    if (file.existsSync()) file.deleteSync();
    temp.renameSync(file.path);
  });
  expect(file.existsSync(), isTrue);
  expect(file.lengthSync(), greaterThan(200));
}

Future<void> _loadDoItFonts() async {
  Future<ByteData> font(String path) async {
    final bytes = await File(path).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  final root = '${_packageRoot('doit_suite_ds')}/assets/fonts';
  final display = FontLoader('packages/doit_suite_ds/HeptaSlab')
    ..addFont(font('$root/HeptaSlab-Regular.ttf'))
    ..addFont(font('$root/HeptaSlab-Medium.ttf'))
    ..addFont(font('$root/HeptaSlab-SemiBold.ttf'))
    ..addFont(font('$root/HeptaSlab-Bold.ttf'));
  final body = FontLoader('packages/doit_suite_ds/PlusJakartaSans')
    ..addFont(font('$root/PlusJakartaSans-Regular.ttf'))
    ..addFont(font('$root/PlusJakartaSans-Medium.ttf'))
    ..addFont(font('$root/PlusJakartaSans-SemiBold.ttf'))
    ..addFont(font('$root/PlusJakartaSans-Bold.ttf'));
  await display.load();
  await body.load();
  await _loadMaterialSymbols();
}

String _packageRoot(String name) {
  final configFile = File('.dart_tool/package_config.json');
  final config = configFile.readAsStringSync();
  final rootUri = RegExp('"name": "$name",\\s*"rootUri": "([^"]+)"')
      .firstMatch(config)!
      .group(1)!;
  final uri = Uri.parse(rootUri);
  if (uri.scheme == 'file') return uri.toFilePath();
  return configFile.parent.uri.resolveUri(uri).toFilePath();
}

Future<void> _loadMaterialSymbols() async {
  final config = File('.dart_tool/package_config.json').readAsStringSync();
  final rootUri = RegExp(
    r'"name": "material_symbols_icons",\s*"rootUri": "([^"]+)"',
  ).firstMatch(config)!.group(1)!;
  final packageRoot = Uri.parse(rootUri).toFilePath();
  final bytes = await File('$packageRoot/lib/fonts/MaterialSymbolsOutlined.ttf')
      .readAsBytes();
  final loader = FontLoader(
    'packages/material_symbols_icons/MaterialSymbolsOutlined',
  )..addFont(Future.value(ByteData.sublistView(Uint8List.fromList(bytes))));
  await loader.load();
}
