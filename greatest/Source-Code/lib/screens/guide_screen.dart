import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Quick guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
        children: [
          Text(
            'Meal costing, made simple',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Use these steps to get a helpful estimate for your recipes.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          const _GuideStep(
            number: '01',
            icon: Icons.edit_note_rounded,
            title: 'Name your meal',
            detail:
                'Give your recipe a name and choose how many people it serves.',
          ),
          const _GuideStep(
            number: '02',
            icon: Icons.shopping_basket_outlined,
            title: 'Add ingredients',
            detail: 'Enter each ingredient, its price per unit, and the amount you use.',
          ),
          const _GuideStep(
            number: '03',
            icon: Icons.calculate_outlined,
            title: 'Review the estimate',
            detail: 'Ingredient cost is price per unit multiplied by quantity. Optional extras and tax are added to the total.',
          ),
          const _GuideStep(
            number: '04',
            icon: Icons.bookmark_add_outlined,
            title: 'Save for later',
            detail: 'Save the calculation to history. Meals stay on this device and work offline.',
          ),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'Total meal cost ÷ servings = cost per serving',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.detail,
  });

  final String number;
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: colors.primaryContainer,
              child: Icon(icon, color: colors.primary, size: 20),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$number  $title',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    detail,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
