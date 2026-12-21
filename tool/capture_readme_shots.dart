import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shopped/app/form_factor.dart';
import 'package:shopped/data/database.dart';

import '../test/support/harness.dart';

/// One-shot: `flutter test tool/capture_readme_shots.dart`
/// Writes a screenshot of each platform into docs/screenshots/.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadDoItFonts();
  });

  testWidgets('capture readme screenshots', (tester) async {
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
      fakeItem('e', 'Butter', category: 'Dairy & Eggs', price: 5.49),
    ];
    final categories = [
      Category(name: 'Produce', sortOrder: 0, color: 0xFF4CAF50),
      Category(name: 'Bakery', sortOrder: 1, color: 0xFFFFB300),
      Category(name: 'Dairy & Eggs', sortOrder: 2, color: 0xFF42A5F5),
    ];
    final outDir = Directory('docs/screenshots')..createSync(recursive: true);

    Future<void> shot({
      required String name,
      required double width,
      required double height,
      required bool scan,
      required TargetPlatform platform,
    }) async {
      debugPlatformScansBarcodes = scan;
      debugDefaultTargetPlatformOverride = platform;
      final key = GlobalKey();
      await pumpShopped(
        tester,
        width: width,
        height: height,
        lists: lists,
        items: items,
        categories: categories,
        themeMode: ThemeMode.dark,
        boundary: key,
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      final bytes = await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return data!.buffer.asUint8List();
      });
      final temp = File('${outDir.path}/$name.part');
      final file = File('${outDir.path}/$name');
      await tester.runAsync(() async {
        await temp.writeAsBytes(bytes!, flush: true);
        if (file.existsSync()) {
          try {
            file.deleteSync();
          } on FileSystemException {
            // Windows may keep the old preview open; overwrite via rename.
          }
        }
        temp.renameSync(file.path);
      });
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(20000));
    }

    await shot(
      name: 'windows.png',
      width: 1200,
      height: 760,
      scan: false,
      platform: TargetPlatform.windows,
    );
    await shot(
      name: 'android.png',
      width: 412,
      height: 915,
      scan: true,
      platform: TargetPlatform.android,
    );
    debugPlatformScansBarcodes = null;
    debugDefaultTargetPlatformOverride = null;
  });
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
  final rootUri = RegExp(
    '"name": "$name",\\s*"rootUri": "([^"]+)"',
  ).firstMatch(config)!.group(1)!;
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
