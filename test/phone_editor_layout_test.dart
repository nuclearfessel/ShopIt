import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopped/data/database.dart';
import 'package:shopped/ui/choice_field.dart';

import 'support/harness.dart';

final _t = DateTime(2026, 1, 1);

Recipe _pasta() =>
    Recipe(id: 'r1', updatedAt: _t, name: 'Pasta', servings: 4, note: '');

RecipeIngredient _onion() => RecipeIngredient(
  id: 'i1',
  updatedAt: _t,
  recipeId: 'r1',
  name: 'Onions',
  quantity: 2,
  unit: '',
  category: 'Produce',
  sortOrder: 0,
);

Future<void> _openPantry(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Go to Pantry'));
  await tester.pumpAndSettle();
}

Future<void> _openRecipes(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Go to Recipes'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('phone pantry add and edit use a full page', (tester) async {
    await pumpShopped(tester, width: 390, height: 844);
    await _openPantry(tester);

    await tester.tap(find.byTooltip('Add pantry item'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Add pantry item'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('Unit'), findsOneWidget);
    final qty = tester.getRect(find.widgetWithText(TextField, 'Quantity'));
    final unit = tester.getRect(find.widgetWithText(TextField, 'Unit'));
    expect(unit.top, greaterThan(qty.bottom - 1));
    expect(qty.width, greaterThan(300));
    await tester.tap(find.byTooltip('Close without adding'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Edit pantry item'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Amount'), findsOneWidget);
  });

  testWidgets('portrait tablet pantry add and edit use a full page', (
    tester,
  ) async {
    await pumpShopped(tester, width: 768, height: 1024);
    await _openPantry(tester);

    await tester.tap(find.byTooltip('Add pantry item'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Add pantry item'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    await tester.tap(find.byTooltip('Close without adding'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Edit pantry item'), findsOneWidget);
  });

  testWidgets('landscape tablet pantry add and edit keep the dialog', (
    tester,
  ) async {
    await pumpShopped(tester, width: 1024, height: 768);
    await _openPantry(tester);

    await tester.tap(find.byTooltip('Add pantry item'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Set date'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Yogurt'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Edit pantry item'), findsOneWidget);
  });

  testWidgets('phone recipe editor is a full page with stacked fields', (
    tester,
  ) async {
    await pumpShopped(
      tester,
      width: 390,
      height: 844,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Recipe'), findsOneWidget);
    expect(find.text('Onions'), findsOneWidget);
    expect(find.text('Add ingredient'), findsWidgets);
    final amount = tester.getRect(find.widgetWithText(TextField, 'Amount'));
    final unit = tester.getRect(find.widgetWithText(TextField, 'Unit'));
    expect(unit.top, greaterThan(amount.bottom - 1));
    expect(find.text('Add to list'), findsOneWidget);
    expect(find.text('Cook'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('portrait desktop recipe editor is a full page', (tester) async {
    await pumpShopped(
      tester,
      width: 800,
      height: 1200,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Recipe'), findsOneWidget);
    expect(find.text('Add to list'), findsOneWidget);
  });

  testWidgets('recipe category pull-down is alphabetical', (tester) async {
    await pumpShopped(
      tester,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
      categories: [
        Category(name: 'Produce', sortOrder: 0),
        Category(name: 'Gluten free', sortOrder: 1),
        Category(name: 'Bakery', sortOrder: 2),
      ],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    final field = tester.widget<ChoiceField<String>>(
      find.byType(ChoiceField<String>),
    );
    final names = [for (final choice in field.choices) choice.label];
    final alphabetical = [...names]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    expect(names, alphabetical);
    expect(names, containsAll(['Bakery', 'Gluten free', 'Produce']));
  });

  testWidgets('phone recipe suggestion tap fills the ingredient', (
    tester,
  ) async {
    await pumpShopped(
      tester,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Add an ingredient'),
      'Red onions',
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Red onions'), findsOneWidget);

    await tester.tap(find.widgetWithText(ListTile, 'Red onions'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Add an ingredient'),
    );
    expect(field.controller?.text, 'Red onions');
    final category = tester.widget<ChoiceField<String>>(
      find.byType(ChoiceField<String>),
    );
    expect(category.value, isNotEmpty);
  });

  testWidgets('recipe category choice after close does not throw', (
    tester,
  ) async {
    await pumpShopped(
      tester,
      width: 390,
      height: 844,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
      categories: [
        Category(name: 'Produce', sortOrder: 0),
        Category(name: 'Bakery', sortOrder: 1),
      ],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Choose a category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bakery').last);
    await tester.tap(find.byTooltip('Close this recipe'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Recipe'), findsNothing);
  });

  testWidgets('pantry and recipes FABs keep unique hero tags', (tester) async {
    await pumpShopped(tester, width: 390, height: 844);
    await _openPantry(tester);
    expect(
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .heroTag,
      'pantry-add',
    );
    await _openRecipes(tester);
    expect(
      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .heroTag,
      'recipes-add',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape desktop recipe editor stays a dialog', (tester) async {
    await pumpShopped(
      tester,
      recipes: [_pasta()],
      recipeIngredients: [_onion()],
    );
    await _openRecipes(tester);
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Add to list'), findsOneWidget);
  });
}
