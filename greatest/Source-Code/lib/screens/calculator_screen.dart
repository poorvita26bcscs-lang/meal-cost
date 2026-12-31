import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/meal_calculation.dart';
import '../providers/meal_calculator_controller.dart';
import '../utils/currency.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.controller});

  final MealCalculatorController controller;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mealName = TextEditingController();
  final _servings = TextEditingController(text: '4');
  final _extraCosts = TextEditingController(text: '0');
  final _taxPercent = TextEditingController(text: '0');
  final List<_IngredientInput> _ingredients = [_IngredientInput()];
  String _currencyCode = 'USD';
  bool _isSaving = false;

  static const _currencies = {
    'USD': 'USD · \$',
    'EUR': 'EUR · €',
    'GBP': 'GBP · £',
    'INR': 'INR · ₹',
    'CAD': 'CAD · CA\$',
    'AUD': 'AUD · A\$',
  };

  double get _ingredientTotal => _ingredients.fold(
    0,
    (total, input) => total + (double.tryParse(input.cost.text) ?? 0),
  );

  double get _extras => double.tryParse(_extraCosts.text) ?? 0;
  double get _tax => double.tryParse(_taxPercent.text) ?? 0;
  double get _subtotal => _ingredientTotal + _extras;
  double get _total => _subtotal * (1 + _tax / 100);
  int get _servingCount => int.tryParse(_servings.text) ?? 0;

  @override
  void dispose() {
    _mealName.dispose();
    _servings.dispose();
    _extraCosts.dispose();
    _taxPercent.dispose();
    for (final ingredient in _ingredients) {
      ingredient.dispose();
    }
    super.dispose();
  }

  void _addIngredient() {
    setState(() => _ingredients.add(_IngredientInput()));
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients.removeAt(index).dispose();
    });
  }

  Future<void> _saveMeal() async {
    if (!_formKey.currentState!.validate()) return;
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one ingredient to calculate a meal.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final meal = MealCalculation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _mealName.text.trim(),
      ingredients: _ingredients
          .map(
            (input) => MealIngredient(
              name: input.name.text.trim(),
              cost: double.parse(input.cost.text),
            ),
          )
          .toList(growable: false),
      servings: int.parse(_servings.text),
      extraCosts: double.parse(_extraCosts.text),
      taxPercent: double.parse(_taxPercent.text),
      currencyCode: _currencyCode,
      createdAt: DateTime.now(),
    );
    final saved = await widget.controller.save(meal);
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Meal saved to your history.'
              : widget.controller.errorMessage!,
        ),
      ),
    );
    if (saved) {
      _mealName.clear();
      _servings.text = '4';
      _extraCosts.text = '0';
      _taxPercent.text = '0';
      for (final ingredient in _ingredients) {
        ingredient.dispose();
      }
      setState(() {
        _ingredients
          ..clear()
          ..add(_IngredientInput());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Meal calculator'), centerTitle: false),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            Text(
              'Build your recipe',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Enter what you use and see the cost per plate.',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle(
                      icon: Icons.restaurant,
                      title: 'Meal details',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _mealName,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Meal name',
                        hintText: 'e.g. Veggie pasta',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Enter a meal name.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _servings,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Servings',
                              prefixIcon: Icon(Icons.people_outline),
                            ),
                            onChanged: (_) => setState(() {}),
                            validator: (value) {
                              final servings = int.tryParse(value ?? '');
                              return servings == null || servings < 1
                                  ? 'Enter at least 1.'
                                  : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _currencyCode,
                            decoration: const InputDecoration(
                              labelText: 'Currency',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            items: _currencies.entries
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _currencyCode = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: _SectionTitle(
                            icon: Icons.shopping_basket_outlined,
                            title: 'Ingredients',
                          ),
                        ),
                        Text(
                          formatCurrency(_currencyCode, _ingredientTotal),
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ..._ingredients.asMap().entries.map(
                      (entry) => _IngredientRow(
                        key: ObjectKey(entry.value),
                        input: entry.value,
                        currencyCode: _currencyCode,
                        canRemove: true,
                        onChanged: () => setState(() {}),
                        onRemove: () => _removeIngredient(entry.key),
                      ),
                    ),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: _addIngredient,
                      icon: const Icon(Icons.add),
                      label: const Text('Add ingredient'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle(icon: Icons.tune, title: 'Other costs'),
                    const SizedBox(height: 8),
                    Text(
                      'Optional packaging, delivery, or tax.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _AmountField(
                            controller: _extraCosts,
                            label: 'Extras',
                            prefix: currencySymbol(_currencyCode),
                            onChanged: () => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AmountField(
                            controller: _taxPercent,
                            label: 'Tax',
                            suffix: '%',
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COST BREAKDOWN',
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _BreakdownLine(
                      label: 'Ingredients + extras',
                      amount: formatCurrency(_currencyCode, _subtotal),
                    ),
                    const SizedBox(height: 7),
                    _BreakdownLine(
                      label: 'Tax (${_tax.toStringAsFixed(1)}%)',
                      amount: formatCurrency(
                        _currencyCode,
                        _subtotal * _tax / 100,
                      ),
                    ),
                    const Divider(height: 22),
                    _BreakdownLine(
                      label: 'Total meal cost',
                      amount: formatCurrency(_currencyCode, _total),
                      emphasized: true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cost per serving · $_servingCount ${_servingCount == 1 ? 'serving' : 'servings'}',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          _servingCount > 0
                              ? formatCurrency(
                                  _currencyCode,
                                  _total / _servingCount,
                                )
                              : '—',
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveMeal,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.bookmark_add_outlined),
              label: Text(_isSaving ? 'Saving…' : 'Save meal calculation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientInput {
  final name = TextEditingController();
  final cost = TextEditingController(text: '0');

  void dispose() {
    name.dispose();
    cost.dispose();
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    super.key,
    required this.input,
    required this.currencyCode,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final _IngredientInput input;
  final String currencyCode;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: TextFormField(
              controller: input.name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredient',
                hintText: 'e.g. Tomatoes',
                isDense: true,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: input.cost,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [_DecimalInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Cost',
                prefixText: '${currencySymbol(currencyCode)} ',
                isDense: true,
              ),
              onChanged: (_) => onChanged(),
              validator: (value) {
                final cost = double.tryParse(value ?? '');
                return cost == null || cost < 0 ? 'Enter a cost' : null;
              },
            ),
          ),
          IconButton(
            tooltip: 'Remove ingredient',
            onPressed: canRemove ? onRemove : null,
            icon: const Icon(Icons.close),
            color: Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.prefix,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final String? prefix;
  final String? suffix;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [_DecimalInputFormatter()],
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefix,
        suffixText: suffix,
      ),
      onChanged: (_) => onChanged(),
      validator: (value) {
        final amount = double.tryParse(value ?? '');
        return amount == null || amount < 0 ? 'Enter a valid amount' : null;
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  const _BreakdownLine({
    required this.label,
    required this.amount,
    this.emphasized = false,
  });

  final String label;
  final String amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = emphasized
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colors.onPrimaryContainer,
            fontWeight: FontWeight.w800,
          )
        : Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onPrimaryContainer);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(amount, style: style),
      ],
    );
  }
}

class _DecimalInputFormatter extends TextInputFormatter {
  const _DecimalInputFormatter();

  static final _validAmount = RegExp(r'^\d*\.?\d{0,2}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return _validAmount.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
