import 'package:flutter_test/flutter_test.dart';
import 'package:meal_cost_calculator/models/meal_calculation.dart';
import 'package:meal_cost_calculator/services/meal_history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('calculates tax-inclusive total and cost per serving', () {
    final meal = MealCalculation(
      id: 'meal-1',
      name: 'Pasta',
      ingredients: const [
        MealIngredient(name: 'Pasta', cost: 8),
        MealIngredient(name: 'Tomatoes', cost: 12),
      ],
      servings: 4,
      extraCosts: 10,
      taxPercent: 10,
      currencyCode: 'USD',
      createdAt: DateTime.utc(2026, 12, 31),
    );

    expect(meal.ingredientTotal, 20);
    expect(meal.subtotal, 30);
    expect(meal.taxAmount, 3);
    expect(meal.totalCost, 33);
    expect(meal.costPerServing, 8.25);
  });

  test('saved meal data round trips with its costs and date', () {
    final meal = MealCalculation(
      id: 'meal-2',
      name: 'Soup',
      ingredients: const [MealIngredient(name: 'Carrots', cost: 2.5)],
      servings: 2,
      extraCosts: 0.5,
      taxPercent: 5,
      currencyCode: 'EUR',
      createdAt: DateTime.utc(2026, 12, 31, 10),
    );

    final restored = MealCalculation.fromJson(meal.toJson());
    expect(restored.name, meal.name);
    expect(restored.ingredients.single.name, 'Carrots');
    expect(restored.totalCost, meal.totalCost);
    expect(restored.createdAt, meal.createdAt);
    expect(restored.currencySymbol, '€');
  });

  test('meal history persists locally', () async {
    SharedPreferences.setMockInitialValues({});
    final store = MealHistoryStore();
    final meal = MealCalculation(
      id: 'meal-3',
      name: 'Oatmeal',
      ingredients: const [MealIngredient(name: 'Oats', cost: 1.25)],
      servings: 1,
      extraCosts: 0,
      taxPercent: 0,
      currencyCode: 'USD',
      createdAt: DateTime.utc(2026, 12, 31),
    );

    await store.save([meal]);

    final meals = await store.load();
    expect(meals, hasLength(1));
    expect(meals.single.name, 'Oatmeal');
    expect(meals.single.totalCost, 1.25);
  });
}
