import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Costing guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'A clearer picture of meal costs',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'A few quick tips to make your estimates useful and consistent.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          const _GuideStep(
            number: '01',
            icon: Icons.shopping_basket_outlined,
            title: 'Add each ingredient',
            description: 'Enter the amount you actually use in the recipe, not the price of a whole pack. For example, if a bag costs \$4 and you use half, enter \$2.',
          ),
          const _GuideStep(
            number: '02',
            icon: Icons.inventory_2_outlined,
            title: 'Include the extras',
            description: 'Add packaging, delivery, or other per-recipe expenses to Extras. Keep tax separate so it is easy to review.',
          ),
          const _GuideStep(
            number: '03',
            icon: Icons.people_outline,
            title: 'Set the number of servings',
            description: 'Use the number of portions the recipe really makes. MealCost divides the total recipe cost by servings to show a per-serving estimate.',
          ),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.functions, color: colors.primary),
                  const SizedBox(height: 12),
                  Text(
                    'The calculation',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recipe total = (ingredients + extras) × (1 + tax rate)\n'
                    'Cost per serving = recipe total ÷ servings',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _GuideStep(
            number: '04',
            icon: Icons.bookmark_outline,
            title: 'Save and compare',
            description: 'Saved calculations stay on this device. Review a meal later from History, or delete an old estimate whenever you like.',
          ),
          const SizedBox(height: 8),
          Text(
            'Estimates are only as accurate as the prices you enter. Update ingredient costs when your grocery prices change.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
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
    required this.description,
  });

  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: colors.primary, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$number  $title',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant, height: 1.4),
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
