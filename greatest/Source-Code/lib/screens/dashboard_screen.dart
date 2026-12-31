import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../providers/meal_calculator_controller.dart';
import '../utils/currency.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onCalculate,
    required this.onHistory,
  });

  final MealCalculatorController controller;
  final VoidCallback onCalculate;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final meals = controller.meals;
          final latest = meals.isEmpty ? null : meals.first;

          return ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9EDDF),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.ramen_dining_rounded,
                      color: Color(0xFF365B43),
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MealCost',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF263B2E),
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'YOUR KITCHEN COMPANION',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.15,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFECE8DE)),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      color: Color(0xFF64815D),
                      size: 21,
                    ),
                  ),
                ],
              ),
              if (controller.errorMessage != null) ...[
                const SizedBox(height: 16),
                _ErrorBanner(message: controller.errorMessage!),
              ],
              const SizedBox(height: 26),
              Text(
                'Good food,\nthoughtful spending.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF263B2E),
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A little planning makes every meal go further.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF77796E),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              _HeroCard(onCalculate: onCalculate),
              const SizedBox(height: 23),
              Row(
                children: [
                  Expanded(
                    child: _OverviewCard(
                      icon: Icons.menu_book_rounded,
                      iconColor: const Color(0xFF55724C),
                      iconBackground: const Color(0xFFEAF0E3),
                      label: 'Recipes saved',
                      value: '${meals.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _OverviewCard(
                      icon: Icons.payments_outlined,
                      iconColor: const Color(0xFFC56F44),
                      iconBackground: const Color(0xFFF9E9DE),
                      label: 'Latest per plate',
                      value: latest == null
                          ? '—'
                          : formatCurrency(
                              latest.currencyCode,
                              latest.costPerServing,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From your kitchen',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: const Color(0xFF29392E),
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.45,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Your latest recipe costs',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF858579),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (meals.isNotEmpty)
                    TextButton(
                      onPressed: onHistory,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('See all'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (controller.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (meals.isEmpty)
                _EmptyMealsCard(onCalculate: onCalculate)
              else
                ...meals
                    .take(3)
                    .map(
                      (meal) => _RecentMealCard(
                        name: meal.name,
                        servings: meal.servings,
                        totalCost: formatCurrency(
                          meal.currencyCode,
                          meal.totalCost,
                        ),
                        perServing: formatCurrency(
                          meal.currencyCode,
                          meal.costPerServing,
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      height: 256,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF354D39), Color(0xFF253C30)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1C283A2C),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -44,
            top: -72,
            child: Container(
              width: 205,
              height: 205,
              decoration: const BoxDecoration(
                color: Color(0x183F6C4D),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -22,
            bottom: -91,
            child: Container(
              width: 174,
              height: 174,
              decoration: const BoxDecoration(
                color: Color(0x12F0A575),
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Positioned(
            right: 12,
            top: 14,
            bottom: 8,
            width: 158,
            child: _FoodIllustration(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 20, 12, 17),
            child: SizedBox(
              width: 202,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x30FFFFFF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFFCF8A),
                          size: 13,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'MADE FOR YOUR TABLE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Make every\nbite count.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.65,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Know your recipe cost, right down to the last serving.',
                    maxLines: 2,
                    style: TextStyle(
                      color: Color(0xFFD8E1D5),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 37,
                    child: FilledButton(
                      onPressed: onCalculate,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        backgroundColor: const Color(0xFFF5BD77),
                        foregroundColor: const Color(0xFF343724),
                        visualDensity: VisualDensity.compact,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Calculate meal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Icon(
              Icons.eco_outlined,
              size: 17,
              color: colors.onPrimary.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodIllustration extends StatelessWidget {
  const _FoodIllustration();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BowlPainter());
  }
}

class _BowlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.54, size.height * 0.52);
    final shadowPaint = Paint()..color = const Color(0x300F2017);
    final platePaint = Paint()..color = const Color(0xFFF8F3E9);
    final rimPaint = Paint()
      ..color = const Color(0xFFE2DAC9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final foodPaint = Paint()..color = const Color(0xFFE7AA5A);
    final tomatoPaint = Paint()..color = const Color(0xFFDB7150);
    final leafPaint = Paint()..color = const Color(0xFF648552);
    final paleLeafPaint = Paint()..color = const Color(0xFF94A66D);

    canvas.drawCircle(center.translate(1, 8), size.width * 0.47, shadowPaint);
    canvas.drawCircle(center, size.width * 0.47, platePaint);
    canvas.drawCircle(center, size.width * 0.405, rimPaint);
    canvas.drawCircle(center, size.width * 0.34, foodPaint);

    final pastaPaint = Paint()
      ..color = const Color(0xFFFFD998)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    for (var index = 0; index < 4; index++) {
      final path = Path()
        ..moveTo(size.width * (0.32 + index * 0.035), size.height * 0.46)
        ..cubicTo(
          size.width * 0.36,
          size.height * (0.36 + index * 0.022),
          size.width * 0.68,
          size.height * (0.37 + index * 0.018),
          size.width * 0.69,
          size.height * 0.53,
        )
        ..cubicTo(
          size.width * 0.7,
          size.height * 0.64,
          size.width * 0.42,
          size.height * (0.65 - index * 0.015),
          size.width * 0.38,
          size.height * 0.55,
        );
      canvas.drawPath(path, pastaPaint);
    }

    final foodCenters = [
      Offset(size.width * 0.43, size.height * 0.42),
      Offset(size.width * 0.61, size.height * 0.44),
      Offset(size.width * 0.57, size.height * 0.61),
      Offset(size.width * 0.4, size.height * 0.58),
    ];
    for (final tomato in foodCenters) {
      canvas.drawCircle(tomato, 8.5, tomatoPaint);
      canvas.drawCircle(
        tomato.translate(-2, -2),
        2,
        Paint()..color = const Color(0xFFFFBE91),
      );
    }

    for (var index = 0; index < 5; index++) {
      final angle = -math.pi / 2 + index * math.pi * 2 / 5;
      final leafCenter = center.translate(
        math.cos(angle) * size.width * 0.22,
        math.sin(angle) * size.height * 0.22,
      );
      canvas.save();
      canvas.translate(leafCenter.dx, leafCenter.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 8),
        index.isEven ? leafPaint : paleLeafPaint,
      );
      canvas.restore();
    }

    final sparklePaint = Paint()..color = const Color(0xFFFFCF8A);
    canvas.drawCircle(
      Offset(size.width * 0.17, size.height * 0.25),
      3,
      sparklePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.35),
      2,
      sparklePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(15, 15, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0EDE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF858579),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: const Color(0xFF29392E),
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMealsCard extends StatelessWidget {
  const _EmptyMealsCard({required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFEDE9DE)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF9E9DE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.soup_kitchen_outlined,
              color: Color(0xFFC56F44),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your recipes start here',
                  style: TextStyle(
                    color: Color(0xFF29392E),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Save your first meal cost.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Calculate your first meal',
            onPressed: onCalculate,
            icon: const Icon(Icons.arrow_forward_rounded),
            color: const Color(0xFF55724C),
          ),
        ],
      ),
    );
  }
}

class _RecentMealCard extends StatelessWidget {
  const _RecentMealCard({
    required this.name,
    required this.servings,
    required this.totalCost,
    required this.perServing,
  });

  final String name;
  final int servings;
  final String totalCost;
  final String perServing;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0EDE5)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF7E9DA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.ramen_dining_rounded,
              color: Color(0xFFC27848),
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF29392E),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$servings ${servings == 1 ? 'serving' : 'servings'}',
                  style: const TextStyle(
                    color: Color(0xFF858579),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                totalCost,
                style: const TextStyle(
                  color: Color(0xFF29392E),
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$perServing / plate',
                style: const TextStyle(color: Color(0xFF858579), fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
