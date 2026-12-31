import 'package:material_ui/material_ui.dart';

import '../models/meal_calculation.dart';
import '../providers/meal_cost_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final MealCostController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved meals')),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.meals.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 52,
                      color: Color(0xFF28734E),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No saved meals yet',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Save a calculation to find it here later.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                children: [
                  Text(
                    '${controller.meals.length} saved ${controller.meals.length == 1 ? 'meal' : 'meals'}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  ...controller.meals.map(
                    (meal) => _HistoryTile(
                      meal: meal,
                      onDelete: () => _confirmDelete(context, meal),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MealCalculation meal,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete saved meal?'),
        content: Text('Remove “${meal.name}” from this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final deleted = await controller.delete(meal.id);
    if (!context.mounted || deleted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(controller.errorMessage ?? 'Meal could not be deleted.'),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.meal, required this.onDelete});

  final MealCalculation meal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = meal.createdAt.toLocal();
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE7F1E8),
          child: Icon(Icons.restaurant_rounded, color: Color(0xFF28734E)),
        ),
        title: Text(
          meal.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text('$dateLabel · ${meal.servings} servings'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _rupees(meal.totalCost),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              '${_rupees(meal.costPerServing)} / serving',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              children: [
                for (final ingredient in meal.ingredients)
                  _HistoryLine(
                    label:
                        '${ingredient.name} · ${ingredient.quantity} ${ingredient.unit}',
                    value: _rupees(ingredient.totalCost),
                  ),
                _HistoryLine(
                  label: 'Other costs and tax',
                  value: _rupees(meal.extraCosts + meal.taxAmount),
                ),
                const Divider(height: 20),
                _HistoryLine(
                  label: 'Cost per serving',
                  value: _rupees(meal.costPerServing),
                  emphasized: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete meal'),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _rupees(double amount) => '₹${amount.toStringAsFixed(2)}';
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine({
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 10),
          Text(value, style: style),
        ],
      ),
    );
  }
}
