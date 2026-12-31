import 'package:flutter_test/flutter_test.dart';
import 'package:meal_cost_calculator/models/ingredient.dart';
import 'package:meal_cost_calculator/models/meal_calculation.dart';
import 'package:meal_cost_calculator/services/meal_history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ingredient totals, tax, and cost per serving are calculated', () {
    const ingredients = [
      Ingredient(name: 'Rice', pricePerUnit: 80, quantity: 0.5, unit: 'kg'),
      Ingredient(name: 'Peas', pricePerUnit: 60, quantity: 0.25, unit: 'kg'),
    ];

    expect(ingredients[0].totalCost, 40);
    expect(calculateIngredientTotal(ingredients), 55);

    final meal = MealCalculation(
      id: 'test-meal',
      name: 'Rice bowl',
      ingredients: ingredients,
      servings: 3,
      extraCosts: 5,
      taxPercent: 10,
      createdAt: DateTime.utc(2026, 12, 31),
    );

    expect(meal.subtotal, 60);
    expect(meal.taxAmount, 6);
    expect(meal.totalCost, 66);
    expect(meal.costPerServing, 22);
  });

  test('cost per serving rejects invalid serving counts', () {
    expect(
      () => calculateCostPerServing(totalMealCost: 100, servings: 0),
      throwsArgumentError,
    );
    expect(
      () =>
          calculateCostPerServing(totalMealCost: double.infinity, servings: 2),
      throwsArgumentError,
    );
  });

  test('meal serializes and restores ingredient data', () {
    final meal = MealCalculation(
      id: 'saved-meal',
      name: 'Dal',
      ingredients: const [
        Ingredient(
          name: 'Lentils',
          pricePerUnit: 120,
          quantity: 0.2,
          unit: 'kg',
        ),
      ],
      servings: 2,
      extraCosts: 0,
      taxPercent: 0,
      createdAt: DateTime.utc(2026, 12, 31),
    );

    final restored = MealCalculation.fromJson(meal.toJson());
    expect(restored.name, meal.name);
    expect(restored.ingredients.single.name, 'Lentils');
    expect(restored.totalCost, meal.totalCost);
    expect(restored.createdAt, meal.createdAt);
  });

  test('meal history persists on the device', () async {
    SharedPreferences.setMockInitialValues({});
    final store = MealHistoryStore();
    final meal = MealCalculation(
      id: 'history-meal',
      name: 'Dal',
      ingredients: const [
        Ingredient(
          name: 'Lentils',
          pricePerUnit: 120,
          quantity: 0.2,
          unit: 'kg',
        ),
      ],
      servings: 2,
      extraCosts: 0,
      taxPercent: 0,
      createdAt: DateTime.utc(2026, 12, 31),
    );

    await store.save([meal]);

    final restored = await store.load();
    expect(restored, hasLength(1));
    expect(restored.single.name, 'Dal');
    expect(restored.single.totalCost, 24);
  });
}
