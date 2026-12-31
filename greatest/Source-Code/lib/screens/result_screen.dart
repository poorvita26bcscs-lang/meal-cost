import 'package:material_ui/material_ui.dart';

import '../models/meal_calculation.dart';
import '../providers/meal_cost_controller.dart';

class MealCostResultScreen extends StatefulWidget {
  const MealCostResultScreen({
    super.key,
    required this.meal,
    required this.controller,
    required this.onReset,
  });

  final MealCalculation meal;
  final MealCostController controller;
  final VoidCallback onReset;

  @override
  State<MealCostResultScreen> createState() => _MealCostResultScreenState();
}

class _MealCostResultScreenState extends State<MealCostResultScreen> {
  bool _isSaving = false;
  bool _saved = false;

  Future<void> _saveMeal() async {
    setState(() => _isSaving = true);
    final success = await widget.controller.save(widget.meal);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _saved = success;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Meal saved to your history.'
              : widget.controller.errorMessage ?? 'Meal could not be saved.',
        ),
      ),
    );
  }

  Future<void> _resetCalculator() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset this meal?'),
        content: const Text(
          'This clears the ingredient list and calculation from the calculator.',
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
    if (reset != true || !mounted) return;
    widget.onReset();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Meal cost results')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 30),
            children: [
              Text(
                meal.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Your meal cost at a glance',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _ResultCard(
                icon: Icons.restaurant_menu_rounded,
                label: 'TOTAL MEAL COST',
                amount: _rupees(meal.totalCost),
                detail: 'For the complete meal',
                emphasized: true,
              ),
              const SizedBox(height: 12),
              _ResultCard(
                icon: Icons.people_outline_rounded,
                label: 'COST PER SERVING',
                amount: _rupees(meal.costPerServing),
                detail:
                    'Based on ${meal.servings} ${meal.servings == 1 ? 'serving' : 'servings'}',
              ),
              const SizedBox(height: 22),
              Text(
                'Cost breakdown',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    children: [
                      for (final ingredient in meal.ingredients)
                        _BreakdownRow(
                          label:
                              '${ingredient.name} · ${_formatQuantity(ingredient.quantity)} ${ingredient.unit}',
                          value: _rupees(ingredient.totalCost),
                        ),
                      _BreakdownRow(
                        label: 'Other costs',
                        value: _rupees(meal.extraCosts),
                      ),
                      _BreakdownRow(
                        label: 'Tax (${meal.taxPercent.toStringAsFixed(1)}%)',
                        value: _rupees(meal.taxAmount),
                      ),
                      const Divider(height: 24),
                      _BreakdownRow(
                        label: 'Total',
                        value: _rupees(meal.totalCost),
                        emphasized: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _isSaving || _saved ? null : _saveMeal,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                icon: Icon(
                  _saved
                      ? Icons.check_circle_outline
                      : Icons.bookmark_add_outlined,
                ),
                label: Text(
                  _isSaving
                      ? 'Saving…'
                      : _saved
                      ? 'Saved to history'
                      : 'Save meal to history',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _resetCalculator,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset calculator'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _rupees(double amount) => '₹${amount.toStringAsFixed(2)}';

  String _formatQuantity(double quantity) =>
      quantity == quantity.roundToDouble()
      ? quantity.toStringAsFixed(0)
      : quantity.toString();
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.detail,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final String amount;
  final String detail;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = emphasized ? Colors.white : const Color(0xFF1E543A);
    final muted = emphasized ? Colors.white70 : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: emphasized ? const Color(0xFF28734E) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: emphasized ? null : Border.all(color: const Color(0xFFDCEBDD)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E543A).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: emphasized
                  ? Colors.white.withValues(alpha: 0.15)
                  : const Color(0xFFE7F1E8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: foreground),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  amount,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(detail, style: TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: emphasized ? FontWeight.w800 : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(value, style: style),
        ],
      ),
    );
  }
}
