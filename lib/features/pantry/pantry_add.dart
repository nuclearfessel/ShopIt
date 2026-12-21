import 'package:flutter/material.dart';

import '../../data/catalog_seed.dart';
import '../../data/database.dart';
import '../../ui/choice_field.dart';
import '../../ui/keyline/keyline_icon.dart';
import '../../ui/phone_page.dart';
import '../../ui/tip.dart';
import '../catalog/catalog_suggestions.dart';
import '../catalog/scan_item.dart';

/// Adds a pantry item. A phone, or a portrait tablet or desktop window, uses
/// a full page. A landscape tablet or desktop window keeps the dialog.
Future<void> showPantryAdd(
  BuildContext context, {
  required AppDatabase db,
  required List<String> categories,
  required String listId,
  required Future<void> Function() onScan,
}) {
  final page = editorUsesPageLayout(context);
  return page
      ? pushPhoneEditorPage<void>(
          context,
          _PantryAddPage(
            db: db,
            categories: categories,
            listId: listId,
            onScan: onScan,
          ),
        )
      : showDialog<void>(
          context: context,
          builder: (ctx) => _PantryAddDialog(
            db: db,
            categories: categories,
            listId: listId,
            onScan: onScan,
          ),
        );
}

class _PantryAddFields {
  _PantryAddFields()
    : name = TextEditingController(),
      qty = TextEditingController(text: '1'),
      unit = TextEditingController(),
      location = TextEditingController();

  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController unit;
  final TextEditingController location;
  DateTime? expiry;
  String category = '';
  String? pickedName;

  void dispose() {
    name.dispose();
    qty.dispose();
    unit.dispose();
    location.dispose();
  }

  void pick(CatalogItem item) {
    name.text = item.name;
    pickedName = item.name;
    category = item.category;
    if (unit.text.isEmpty) unit.text = item.defaultUnit;
  }

  Future<void> add(AppDatabase db, String listId) async {
    final n = name.text.trim();
    if (n.isEmpty) return;
    await db.addPantryItem(
      n,
      quantity: double.tryParse(qty.text.trim()) ?? 1,
      unit: unit.text.trim(),
      expiryDate: expiry,
      location: location.text.trim(),
      category: category.isEmpty ? 'Other' : category,
      listId: listId,
    );
  }
}

class _PantryAddDialog extends StatefulWidget {
  const _PantryAddDialog({
    required this.db,
    required this.categories,
    required this.listId,
    required this.onScan,
  });

  final AppDatabase db;
  final List<String> categories;
  final String listId;
  final Future<void> Function() onScan;

  @override
  State<_PantryAddDialog> createState() => _PantryAddDialogState();
}

class _PantryAddDialogState extends State<_PantryAddDialog> {
  final _fields = _PantryAddFields();

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    Navigator.pop(context);
    await widget.onScan();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _fields.expiry ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (d != null) setState(() => _fields.expiry = d);
  }

  Future<void> _add() async {
    if (_fields.name.text.trim().isEmpty) return;
    await _fields.add(widget.db, widget.listId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add pantry item'),
      content: SingleChildScrollView(
        child: _PantryAddForm(
          fields: _fields,
          categories: widget.categories,
          stacked: false,
          onChanged: () => setState(() {}),
          onScan: _scan,
          onPickDate: _pickDate,
        ),
      ),
      actions: [
        Tip(
          'Close without adding',
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ),
        Tip(
          'Add to your pantry',
          child: FilledButton(onPressed: _add, child: const Text('Add')),
        ),
      ],
    );
  }
}

class _PantryAddPage extends StatefulWidget {
  const _PantryAddPage({
    required this.db,
    required this.categories,
    required this.listId,
    required this.onScan,
  });

  final AppDatabase db;
  final List<String> categories;
  final String listId;
  final Future<void> Function() onScan;

  @override
  State<_PantryAddPage> createState() => _PantryAddPageState();
}

class _PantryAddPageState extends State<_PantryAddPage> {
  final _fields = _PantryAddFields();

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    Navigator.pop(context);
    await widget.onScan();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _fields.expiry ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (d != null) setState(() => _fields.expiry = d);
  }

  Future<void> _add() async {
    if (_fields.name.text.trim().isEmpty) return;
    await _fields.add(widget.db, widget.listId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Close without adding',
          icon: const KeylineIcon(KeylineIcons.x),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add pantry item'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _PantryAddForm(
            fields: _fields,
            categories: widget.categories,
            stacked: true,
            onChanged: () => setState(() {}),
            onScan: _scan,
            onPickDate: _pickDate,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Tip(
            'Add to your pantry',
            child: FilledButton(onPressed: _add, child: const Text('Add')),
          ),
        ),
      ),
    );
  }
}

class _PantryAddForm extends StatelessWidget {
  const _PantryAddForm({
    required this.fields,
    required this.categories,
    required this.stacked,
    required this.onChanged,
    required this.onScan,
    required this.onPickDate,
  });

  final _PantryAddFields fields;
  final List<String> categories;
  final bool stacked;
  final VoidCallback onChanged;
  final VoidCallback onScan;
  final VoidCallback onPickDate;

  String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final qty = TextField(
      controller: fields.qty,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Quantity'),
    );
    final unit = TextField(
      controller: fields.unit,
      decoration: const InputDecoration(labelText: 'Unit'),
    );
    final expiry = fields.expiry;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: fields.name,
          autofocus: true,
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            labelText: 'Search or add an item',
            prefixIcon: const KeylineIcon(KeylineIcons.search),
            suffixIcon: ScanItemButton(onScan: onScan),
          ),
        ),
        CatalogSuggestions(
          query: fields.pickedName == fields.name.text ? '' : fields.name.text,
          onPick: (i) {
            fields.pick(i);
            onChanged();
          },
        ),
        if (stacked) const SizedBox(height: 16),
        Tip(
          'Choose a category',
          child: ChoiceField<String>(
            value: fields.category.isEmpty ? null : fields.category,
            decoration: const InputDecoration(labelText: 'Category'),
            choices: [
              for (final c
                  in categories.isEmpty ? catalogSeed.keys : categories)
                Choice(c, c),
            ],
            onChanged: (v) {
              fields.category = v;
              onChanged();
            },
          ),
        ),
        if (stacked) ...[
          const SizedBox(height: 16),
          qty,
          const SizedBox(height: 16),
          unit,
          const SizedBox(height: 16),
        ] else
          Row(
            children: [
              Expanded(child: qty),
              const SizedBox(width: 12),
              Expanded(child: unit),
            ],
          ),
        TextField(
          controller: fields.location,
          decoration: InputDecoration(
            labelText: stacked ? 'Location' : 'Location (fridge, shelf, ...)',
            hintText: stacked ? 'fridge, shelf, freezer...' : null,
          ),
        ),
        SizedBox(height: stacked ? 16 : 8),
        if (stacked)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onPickDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Expiry date',
                suffixIcon: expiry == null
                    ? const KeylineIcon(KeylineIcons.calendar)
                    : IconButton(
                        tooltip: 'Clear date',
                        icon: const KeylineIcon(KeylineIcons.x),
                        onPressed: () {
                          fields.expiry = null;
                          onChanged();
                        },
                      ),
              ),
              child: Tip(
                'Choose an expiry date',
                child: Text(
                  expiry == null ? 'Not set' : _date(expiry),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: expiry == null
                        ? Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.4)
                        : null,
                  ),
                ),
              ),
            ),
          )
        else
          Row(
            children: [
              Expanded(
                child: Text(
                  expiry == null
                      ? 'No expiry date'
                      : 'Expires ${_date(expiry)}',
                ),
              ),
              Tip(
                'Choose an expiry date',
                child: TextButton(
                  onPressed: onPickDate,
                  child: const Text('Set date'),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
