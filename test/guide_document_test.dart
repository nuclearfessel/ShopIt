import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/features/guide/guide_document.dart';

void main() {
  test('usage.md parses into the in-app guide sections', () {
    final markdown = File('docs/usage.md').readAsStringSync();
    final document = parseGuide(markdown);

    expect(document.jumps.map((jump) => jump.label), [
      'On each platform',
      'Controls',
      'Shopping',
      'Pantry',
      'Recipes',
      'Sales tax',
      'Swipe',
      'Sync between phone and computer',
      'Appearance and About',
    ]);
    expect(document.intro, isNotEmpty);
    expect(
      document.intro.any(
        (block) =>
            block.kind == GuideBlockKind.body &&
            block.text.contains('The app is named'),
      ),
      isTrue,
    );
    expect(
      document.intro.any((block) => block.asset.contains('readme-banner')),
      isFalse,
    );

    final pantry = document.sections.firstWhere(
      (section) => section.id == 'pantry',
    );
    expect(
      pantry.blocks
          .where((block) => block.kind == GuideBlockKind.shot)
          .map((block) => block.asset),
      containsAll([
        'docs/screenshots/pantry.png',
        'docs/screenshots/pantry-add.png',
        'docs/screenshots/pantry-edit.png',
      ]),
    );
    expect(
      pantry.blocks
          .firstWhere(
            (block) => block.asset == 'docs/screenshots/pantry-add.png',
          )
          .width,
      280,
    );
    expect(
      pantry.blocks
          .firstWhere((block) => block.asset == 'docs/screenshots/pantry.png')
          .width,
      720,
    );

    final recipes = document.sections.firstWhere(
      (section) => section.id == 'recipes',
    );
    expect(
      recipes.blocks
          .where((block) => block.kind == GuideBlockKind.shot)
          .map((block) => block.asset),
      containsAll([
        'docs/screenshots/recipes.png',
        'docs/screenshots/recipe-edit.png',
      ]),
    );

    final controls = document.sections.firstWhere(
      (section) => section.id == 'controls',
    );
    expect(
      controls.blocks.any(
        (block) =>
            block.kind == GuideBlockKind.subhead &&
            block.text == 'Keyboard shortcuts',
      ),
      isTrue,
    );
    expect(
      controls.blocks.any(
        (block) =>
            block.kind == GuideBlockKind.bullets &&
            block.items.any((item) => item.contains('Ctrl+1')) &&
            block.items.any((item) => item.contains('Command+Option+G')),
      ),
      isTrue,
    );
    final table = controls.blocks.firstWhere(
      (block) => block.kind == GuideBlockKind.table,
    );
    expect(table.rows.length, greaterThan(10));
    expect(table.rows.first.first.toLowerCase(), contains('icon'));

    expect(
      guideAssetPath('assets/brand/Graphics/workflow-dark.svg'),
      'docs/assets/brand/Graphics/workflow-dark.png',
    );
    expect(guideAssetPath('icons/pantry.png'), 'docs/icons/pantry.png');
  });

  test('stripGuideChrome drops the title, lockup, and banner', () {
    const markdown = '''
# Using Shopped

<p align="center">
  <img src="assets/brand/Brand/shopped-horizontal-dark.svg" alt="Shopped primary logo">
</p>

<img src="assets/brand/Graphics/readme-banner-dark.svg" alt="banner">

The app is named **Shopped**.
''';
    expect(stripGuideChrome(markdown), startsWith('The app is named'));
  });
}
