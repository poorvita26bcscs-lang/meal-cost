import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/ingredient.dart';
import '../models/meal_calculation.dart';
import '../providers/meal_cost_controller.dart';
import 'result_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.controller});

  final MealCostController controller;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _detailsFormKey = GlobalKey<FormState>();
  final _ingredientFormKey = GlobalKey<FormState>();
  final _extraCostsFormKey = GlobalKey<FormState>();
  final _mealName = TextEditingController();
  final _servings = TextEditingController(text: '4');
  final _ingredientName = TextEditingController();
  final _pricePerUnit = TextEditingController();
  final _quantity = TextEditingController();
  final _extraCosts = TextEditingController(text: '0');
  final _taxPercent = TextEditingController(text: '0');
  final List<Ingredient> _ingredients = [];
  String _selectedUnit = 'g';

  static const _units = ['g', 'kg', 'ml', 'L', 'piece'];

  @override
  void dispose() {
    _mealName.dispose();
    _servings.dispose();
    _ingredientName.dispose();
    _pricePerUnit.dispose();
    _quantity.dispose();
    _extraCosts.dispose();
    _taxPercent.dispose();
    super.dispose();
  }

  bool get _hasPendingIngredient =>
      _ingredientName.text.trim().isNotEmpty ||
      _pricePerUnit.text.trim().isNotEmpty ||
      _quantity.text.trim().isNotEmpty;

  String? _validateMealName(String? value) =>
      value == null || value.trim().isEmpty ? 'Enter a meal name.' : null;

  String? _validateIngredientName(String? value) =>
      value == null || value.trim().isEmpty
      ? 'Enter an ingredient name.'
      : null;

  String? _validatePrice(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a valid price.';
    }
    return null;
  }

  String? _validateQuantity(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter an amount above zero.';
    }
    return null;
  }

  String? _validateServings(String? value) {
    final count = int.tryParse(value ?? '');
    if (count == null || count <= 0) return 'Enter at least 1 serving.';
    return null;
  }

  String? _validateNonNegative(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a valid amount.';
    }
    return null;
  }

  String? _validateTax(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || !number.isFinite || number < 0 || number > 1000) {
      return 'Enter a percentage from 0 to 1000.';
    }
    return null;
  }

  bool _addIngredient() {
    final validationErrors = [
      _validateIngredientName(_ingredientName.text),
      _validatePrice(_pricePerUnit.text),
      _validateQuantity(_quantity.text),
    ].whereType<String>().toList();
    if (validationErrors.isNotEmpty) {
      _ingredientFormKey.currentState?.validate();
      if (_ingredientFormKey.currentState == null) {
        _showMessage(validationErrors.first);
      }
      return false;
    }

    final ingredient = Ingredient(
      name: _ingredientName.text.trim(),
      pricePerUnit: double.parse(_pricePerUnit.text),
      quantity: double.parse(_quantity.text),
      unit: _selectedUnit,
    );
    if (!ingredient.totalCost.isFinite) {
      _showMessage('That price and quantity produce an invalid cost.');
      return false;
    }

    setState(() {
      _ingredients.add(ingredient);
      _ingredientName.clear();
      _pricePerUnit.clear();
      _quantity.clear();
      _selectedUnit = 'g';
      _ingredientFormKey.currentState?.reset();
    });
    return true;
  }

  Future<void> _editIngredient(int index) async {
    final edited = await showDialog<Ingredient>(
      context: context,
      builder: (context) =>
          _EditIngredientDialog(ingredient: _ingredients[index]),
    );
    if (edited != null && mounted) {
      setState(() => _ingredients[index] = edited);
    }
  }

  void _removeIngredient(int index) {
    final removed = _ingredients[index];
    setState(() => _ingredients.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removed.name} removed.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (mounted) setState(() => _ingredients.insert(index, removed));
          },
        ),
      ),
    );
  }

  Future<void> _clearIngredients() async {
    if (_ingredients.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all ingredients?'),
        content: const Text('Remove every ingredient from this meal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(_ingredients.clear);
    }
  }

  Future<void> _resetForm() async {
    final hasData =
        _ingredients.isNotEmpty ||
        _mealName.text.isNotEmpty ||
        _servings.text != '4' ||
        _ingredientName.text.isNotEmpty ||
        _pricePerUnit.text.isNotEmpty ||
        _quantity.text.isNotEmpty ||
        _extraCosts.text != '0' ||
        _taxPercent.text != '0';
    if (!hasData) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset calculator?'),
        content: const Text(
          'Clear all meal details, ingredients, and entered costs?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _clearForm();
  }

  void _clearForm() {
    setState(() {
      _mealName.clear();
      _servings.clear();
      _ingredientName.clear();
      _pricePerUnit.clear();
      _quantity.clear();
      _extraCosts.clear();
      _taxPercent.clear();
      _ingredients.clear();
      _selectedUnit = 'g';
      _detailsFormKey.currentState?.reset();
      _ingredientFormKey.currentState?.reset();
      _extraCostsFormKey.currentState?.reset();
    });
  }

  Future<void> _calculate() async {
    FocusScope.of(context).unfocus();
    if (_hasPendingIngredient && !_addIngredient()) return;
    final validationErrors = [
      _validateMealName(_mealName.text),
      _validateServings(_servings.text),
      _validateNonNegative(_extraCosts.text),
      _validateTax(_taxPercent.text),
    ].whereType<String>().toList();
    if (validationErrors.isNotEmpty) {
      _detailsFormKey.currentState?.validate();
      _extraCostsFormKey.currentState?.validate();
      _showMessage(validationErrors.first);
      return;
    }
    if (_ingredients.isEmpty) {
      _showMessage('Add at least one ingredient before calculating.');
      return;
    }

    final servings = int.parse(_servings.text);
    final extraCosts = double.parse(_extraCosts.text);
    final taxPercent = double.parse(_taxPercent.text);
    final subtotal = calculateIngredientTotal(_ingredients) + extraCosts;
    final totalCost = subtotal * (1 + taxPercent / 100);
    if (!subtotal.isFinite || !totalCost.isFinite) {
      _showMessage('These values produce an invalid total cost.');
      return;
    }

    final meal = MealCalculation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _mealName.text.trim(),
      ingredients: List.unmodifiable(_ingredients),
      servings: servings,
      extraCosts: extraCosts,
      taxPercent: taxPercent,
      createdAt: DateTime.now(),
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MealCostResultScreen(
          meal: meal,
          controller: widget.controller,
          onReset: _clearForm,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal calculator'),
        actions: [
          TextButton.icon(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh_rounded, size: 19),
            label: const Text('Reset'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            key: const Key('calculator-scroll-view'),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              Text(
                'Build your recipe',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 5),
              Text(
                'Add ingredients and see the cost per plate.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 17),
              _panel(
                context,
                child: Form(
                  key: _detailsFormKey,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 470;
                      final fieldWidth = isWide
                          ? (constraints.maxWidth - 12) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: fieldWidth,
                            child: TextFormField(
                              controller: _mealName,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(
                                labelText: 'Meal name',
                                hintText: 'e.g. Vegetable pulao',
                                prefixIcon: Icon(Icons.restaurant_outlined),
                              ),
                              validator: _validateMealName,
                            ),
                          ),
                          SizedBox(
                            width: fieldWidth,
                            child: TextFormField(
                              controller: _servings,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                labelText: 'Number of people / servings',
                                prefixIcon: Icon(Icons.people_outline),
                              ),
                              validator: _validateServings,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _panel(
                context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeader(
                      icon: Icons.shopping_basket_outlined,
                      title: 'Add an ingredient',
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Enter the price for one unit, then the amount used.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 14),
                    Form(
                      key: _ingredientFormKey,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final fieldWidth = width > 620
                              ? (width - 24) / 3
                              : width > 390
                              ? (width - 12) / 2
                              : width;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: width,
                                child: TextFormField(
                                  controller: _ingredientName,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: const InputDecoration(
                                    labelText: 'Ingredient name',
                                    hintText: 'e.g. Basmati rice',
                                    prefixIcon: Icon(Icons.eco_outlined),
                                  ),
                                  validator: _validateIngredientName,
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: TextFormField(
                                  controller: _pricePerUnit,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: const [
                                    _DecimalInputFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Price per unit',
                                    prefixText: '₹ ',
                                  ),
                                  validator: _validatePrice,
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: TextFormField(
                                  controller: _quantity,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: const [
                                    _DecimalInputFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Quantity used',
                                  ),
                                  validator: _validateQuantity,
                                ),
                              ),
                              SizedBox(
                                width: fieldWidth,
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedUnit,
                                  decoration: const InputDecoration(
                                    labelText: 'Unit',
                                  ),
                                  items: _units
                                      .map(
                                        (unit) => DropdownMenuItem(
                                          value: unit,
                                          child: Text(unit),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _selectedUnit = value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _addIngredient,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add ingredient'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _ingredientsPanel(context),
              const SizedBox(height: 14),
              _panel(
                context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeader(
                      icon: Icons.tune_rounded,
                      title: 'Other costs (optional)',
                    ),
                    const SizedBox(height: 12),
                    Form(
                      key: _extraCostsFormKey,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth > 470
                              ? (constraints.maxWidth - 12) / 2
                              : constraints.maxWidth;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: width,
                                child: TextFormField(
                                  controller: _extraCosts,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: const [
                                    _DecimalInputFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Extra costs',
                                    hintText: 'Packaging, delivery, etc.',
                                    prefixText: '₹ ',
                                  ),
                                  validator: _validateNonNegative,
                                ),
                              ),
                              SizedBox(
                                width: width,
                                child: TextFormField(
                                  controller: _taxPercent,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: const [
                                    _DecimalInputFormatter(),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'Tax (optional)',
                                    suffixText: '%',
                                  ),
                                  validator: _validateTax,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _calculate,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Calculate meal cost'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ingredientsPanel(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = calculateIngredientTotal(_ingredients);

    return _panel(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: _SectionHeader(
                  icon: Icons.format_list_bulleted_rounded,
                  title: 'Ingredients',
                ),
              ),
              Text(
                _rupees(total),
                style: const TextStyle(
                  color: Color(0xFF28734E),
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (_ingredients.isNotEmpty)
                IconButton(
                  onPressed: _clearIngredients,
                  tooltip: 'Clear all ingredients',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  color: colors.error,
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_ingredients.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Added ingredients will appear here.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            )
          else
            for (var index = 0; index < _ingredients.length; index++)
              _IngredientTile(
                ingredient: _ingredients[index],
                onEdit: () => _editIngredient(index),
                onDelete: () => _removeIngredient(index),
              ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context, {required Widget child}) {
    return Card(
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _rupees(double amount) => '₹${amount.toStringAsFixed(2)}';
}

class _EditIngredientDialog extends StatefulWidget {
  const _EditIngredientDialog({required this.ingredient});

  final Ingredient ingredient;

  @override
  State<_EditIngredientDialog> createState() => _EditIngredientDialogState();
}

class _EditIngredientDialogState extends State<_EditIngredientDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _quantity;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.ingredient.name);
    _price = TextEditingController(
      text: widget.ingredient.pricePerUnit.toString(),
    );
    _quantity = TextEditingController(
      text: widget.ingredient.quantity.toString(),
    );
    _unit = widget.ingredient.unit;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _quantity.dispose();
    super.dispose();
  }

  String? _validateName(String? value) => value == null || value.trim().isEmpty
      ? 'Enter an ingredient name.'
      : null;

  String? _validatePrice(String? value) {
    final parsed = double.tryParse(value ?? '');
    return parsed == null || !parsed.isFinite || parsed < 0
        ? 'Enter a valid price.'
        : null;
  }

  String? _validateQuantity(String? value) {
    final parsed = double.tryParse(value ?? '');
    return parsed == null || !parsed.isFinite || parsed <= 0
        ? 'Enter an amount above zero.'
        : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final ingredient = Ingredient(
      name: _name.text.trim(),
      pricePerUnit: double.parse(_price.text),
      quantity: double.parse(_quantity.text),
      unit: _unit,
    );
    if (!ingredient.totalCost.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That price and quantity produce an invalid cost.'),
        ),
      );
      return;
    }
    Navigator.pop(context, ingredient);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit ingredient'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 440),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient name',
                  ),
                  validator: _validateName,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [_DecimalInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Price per unit',
                    prefixText: '₹ ',
                  ),
                  validator: _validatePrice,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantity,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [_DecimalInputFormatter()],
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  validator: _validateQuantity,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _unit,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Unit'),
                  items: _CalculatorScreenState._units
                      .map(
                        (unit) =>
                            DropdownMenuItem(value: unit, child: Text(unit)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _unit = value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
      ],
    );
  }
}

class _IngredientTile extends StatelessWidget {
  const _IngredientTile({
    required this.ingredient,
    required this.onEdit,
    required this.onDelete,
  });

  final Ingredient ingredient;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: colors.primaryContainer,
            child: Icon(Icons.eco_outlined, size: 19, color: colors.primary),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${_quantityText(ingredient.quantity)} ${ingredient.unit} · '
                  '₹${ingredient.pricePerUnit.toStringAsFixed(2)} / ${ingredient.unit}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '₹${ingredient.totalCost.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFF28734E),
              fontWeight: FontWeight.w900,
            ),
          ),
          IconButton(
            tooltip: 'Edit ${ingredient.name}',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 19),
          ),
          IconButton(
            tooltip: 'Remove ${ingredient.name}',
            onPressed: onDelete,
            icon: const Icon(Icons.close_rounded, size: 20),
            color: colors.error,
          ),
        ],
      ),
    );
  }

  String _quantityText(double quantity) => quantity == quantity.roundToDouble()
      ? quantity.toStringAsFixed(0)
      : quantity.toString();
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _DecimalInputFormatter extends TextInputFormatter {
  const _DecimalInputFormatter();

  static final _valid = RegExp(r'^\d*\.?\d{0,3}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _valid.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
