import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/catalog_seed.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../ui/choice_field.dart';
import '../../ui/keyline/keyline_icon.dart';
import '../../ui/phone_page.dart';
import '../../ui/tip.dart';
import '../catalog/catalog_suggestions.dart';

Future<void> showRecipeEditor(BuildContext context, {required Recipe recipe}) {
  final editor = RecipeEditorDialog(
    recipeId: recipe.id,
    initial: recipe,
    asPage: editorUsesPageLayout(context),
  );
  if (editor.asPage) {
    return pushPhoneEditorPage<void>(context, editor);
  }
  return showDialog<void>(context: context, builder: (_) => editor);
}

class RecipeEditorDialog extends ConsumerStatefulWidget {
  const RecipeEditorDialog({
    super.key,
    required this.recipeId,
    required this.initial,
    this.asPage = false,
  });

  final String recipeId;
  final Recipe initial;

  /// Phone, or portrait tablet/desktop: a full page. Landscape: the dialog.
  final bool asPage;

  @override
  ConsumerState<RecipeEditorDialog> createState() => _RecipeEditorDialogState();
}

class _RecipeEditorDialogState extends ConsumerState<RecipeEditorDialog> {
  late final TextEditingController _name;
  late final TextEditingController _servings;
  late final TextEditingController _ingredientName;
  late final TextEditingController _ingredientQty;
  late final TextEditingController _ingredientUnit;
  String _ingredientCategory = '';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial.name);
    _servings = TextEditingController(text: _qtyText(widget.initial.servings));
    _ingredientName = TextEditingController();
    _ingredientQty = TextEditingController(text: '1');
    _ingredientUnit = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _servings.dispose();
    _ingredientName.dispose();
    _ingredientQty.dispose();
    _ingredientUnit.dispose();
    super.dispose();
  }

  double get _servingsValue =>
      double.tryParse(_servings.text.trim()) ?? widget.initial.servings;

  Future<void> _saveHeader() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    await ref
        .read(databaseProvider)
        .updateRecipe(widget.recipeId, name: name, servings: _servingsValue);
  }

  Future<void> _addIngredient() async {
    final name = _ingredientName.text.trim();
    if (name.isEmpty) return;
    await _saveHeader();
    await ref
        .read(databaseProvider)
        .addRecipeIngredient(
          widget.recipeId,
          name,
          quantity: double.tryParse(_ingredientQty.text.trim()) ?? 1,
          unit: _ingredientUnit.text.trim(),
          category: _ingredientCategory,
        );
    if (!mounted) return;
    setState(() {
      _ingredientName.clear();
      _ingredientQty.text = '1';
      _ingredientUnit.clear();
      _ingredientCategory = '';
    });
  }

  Future<void> _addToList() async {
    await _saveHeader();
    if (!mounted) return;
    final lists = ref.read(listsProvider).value ?? const <ShoppingList>[];
    if (lists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Make a shopping list first.')),
      );
      return;
    }
    String listId = lists.first.id;
    final cook = TextEditingController(text: _servings.text);
    final chosen = await showDialog<(String, double)?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add to shopping list'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tip(
                'Choose a shopping list',
                child: ChoiceField<String>(
                  value: listId,
                  decoration: const InputDecoration(labelText: 'List'),
                  choices: [
                    for (final list in lists) Choice(list.id, list.name),
                  ],
                  onChanged: (v) => setLocal(() => listId = v),
                ),
              ),
              TextField(
                controller: cook,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Servings to shop for',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, (
                listId,
                double.tryParse(cook.text.trim()) ?? _servingsValue,
              )),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    cook.dispose();
    if (chosen == null || !mounted) return;
    final db = ref.read(databaseProvider);
    final plan = await db.planRecipeShop(
      widget.recipeId,
      cookServings: chosen.$2,
    );
    await db.applyRecipeShopPlan(
      chosen.$1,
      plan,
      recipeName: _name.text.trim(),
    );
    if (!mounted) return;
    final skipped = plan.skipped.map((line) => line.name).join(', ');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Added to the list'),
        content: Text(
          plan.add.isEmpty
              ? 'The pantry already covers this recipe.'
              : [
                  'Added ${plan.add.length} '
                      '${plan.add.length == 1 ? 'item' : 'items'}.',
                  if (plan.skipped.isNotEmpty) 'Skipped: $skipped.',
                ].join(' '),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _cook() async {
    await _saveHeader();
    if (!mounted) return;
    final cook = TextEditingController(text: _servings.text);
    final servings = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cook this recipe'),
        content: TextField(
          controller: cook,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Servings cooked',
            helperText: 'Amounts come off the pantry.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(cook.text.trim()) ?? _servingsValue,
            ),
            child: const Text('Cook'),
          ),
        ],
      ),
    );
    cook.dispose();
    if (servings == null || !mounted) return;
    await ref
        .read(databaseProvider)
        .cookRecipe(widget.recipeId, cookServings: servings);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pantry amounts were updated.')),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${_name.text.trim()}?'),
        content: const Text('The recipe is removed. Lists are not changed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(databaseProvider).deleteRecipe(widget.recipeId);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _closePage() async {
    await _saveHeader();
    if (mounted) Navigator.pop(context);
  }

  Widget _fields({
    required List<RecipeIngredient> ingredients,
    required List<String> categories,
    required bool stacked,
  }) {
    final amount = TextField(
      controller: _ingredientQty,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Amount'),
    );
    final unit = TextField(
      controller: _ingredientUnit,
      decoration: const InputDecoration(labelText: 'Unit'),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Name'),
          onSubmitted: (_) => _saveHeader(),
        ),
        if (stacked) const SizedBox(height: 16),
        TextField(
          controller: _servings,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Servings'),
          onSubmitted: (_) => _saveHeader(),
        ),
        const SizedBox(height: 16),
        Text('Ingredients', style: Theme.of(context).textTheme.titleSmall),
        if (ingredients.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Add the names you would search for in Shopped.'),
          ),
        for (final line in ingredients)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: !stacked,
            title: Text(line.name),
            subtitle: Text(
              [
                _qtyText(line.quantity),
                if (line.unit.isNotEmpty) line.unit,
                if (line.category.isNotEmpty) line.category,
              ].join(' · '),
            ),
            trailing: IconButton(
              tooltip: 'Remove ${line.name}',
              icon: const KeylineIcon(KeylineIcons.bin),
              onPressed: () =>
                  ref.read(databaseProvider).deleteRecipeIngredient(line.id),
            ),
          ),
        if (stacked) ...[
          const Divider(height: 24),
          Text(
            'Add an ingredient',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: _ingredientName,
          decoration: const InputDecoration(
            labelText: 'Add an ingredient',
            prefixIcon: KeylineIcon(KeylineIcons.search),
          ),
          onChanged: (_) {
            if (mounted) setState(() {});
          },
        ),
        CatalogSuggestions(
          query: _ingredientName.text,
          onPick: (item) {
            if (!mounted) return;
            setState(() {
              _ingredientName.text = item.name;
              _ingredientCategory = item.category;
              if (_ingredientUnit.text.isEmpty) {
                _ingredientUnit.text = item.defaultUnit;
              }
            });
          },
        ),
        if (stacked) ...[
          const SizedBox(height: 16),
          amount,
          const SizedBox(height: 16),
          unit,
        ] else
          Row(
            children: [
              Expanded(child: amount),
              const SizedBox(width: 12),
              Expanded(child: unit),
            ],
          ),
        Tip(
          'Choose a category',
          child: ChoiceField<String>(
            value: _ingredientCategory.isEmpty ? null : _ingredientCategory,
            decoration: const InputDecoration(labelText: 'Category'),
            choices: [for (final name in categories) Choice(name, name)],
            onChanged: (v) {
              if (!mounted) return;
              setState(() => _ingredientCategory = v);
            },
          ),
        ),
        if (stacked)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Tip(
              'Add this ingredient to the recipe',
              child: FilledButton(
                onPressed: _addIngredient,
                child: const Text('Add ingredient'),
              ),
            ),
          )
        else
          Align(
            alignment: Alignment.centerRight,
            child: Tip(
              'Add this ingredient to the recipe',
              child: TextButton(
                onPressed: _addIngredient,
                child: const Text('Add ingredient'),
              ),
            ),
          ),
      ],
    );
  }

  List<String> _categories() => [
    ...{
      ...catalogSeed.keys,
      if (ref.watch(categoriesProvider).value != null)
        for (final row in ref.watch(categoriesProvider).value!) row.name,
      if (_ingredientCategory.isNotEmpty) _ingredientCategory,
    },
  ]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  @override
  Widget build(BuildContext context) {
    final ingredients =
        ref.watch(recipeIngredientsProvider(widget.recipeId)).value ??
        const <RecipeIngredient>[];
    final categories = _categories();
    if (widget.asPage) {
      return PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _saveHeader();
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: IconButton(
              tooltip: 'Close this recipe',
              icon: const KeylineIcon(KeylineIcons.x),
              onPressed: _closePage,
            ),
            title: const Text('Recipe'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _fields(
                ingredients: ingredients,
                categories: categories,
                stacked: true,
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Tip(
                    'Put missing ingredients on a shopping list',
                    child: FilledButton(
                      onPressed: _addToList,
                      child: const Text('Add to list'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Tip(
                    'Take these amounts off the pantry',
                    child: OutlinedButton(
                      onPressed: _cook,
                      child: const Text('Cook'),
                    ),
                  ),
                  Tip(
                    'Remove this recipe',
                    child: TextButton(
                      onPressed: _delete,
                      child: const Text('Delete'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return AlertDialog(
      title: const Text('Recipe'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: _fields(
            ingredients: ingredients,
            categories: categories,
            stacked: false,
          ),
        ),
      ),
      actions: [
        Tip(
          'Remove this recipe',
          child: TextButton(onPressed: _delete, child: const Text('Delete')),
        ),
        Tip(
          'Take these amounts off the pantry',
          child: TextButton(onPressed: _cook, child: const Text('Cook')),
        ),
        Tip(
          'Put missing ingredients on a shopping list',
          child: FilledButton(
            onPressed: _addToList,
            child: const Text('Add to list'),
          ),
        ),
      ],
    );
  }
}

String _qtyText(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
