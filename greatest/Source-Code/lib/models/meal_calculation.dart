import 'ingredient.dart';

class MealCalculation {
  const MealCalculation({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.servings,
    required this.extraCosts,
    required this.taxPercent,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<Ingredient> ingredients;
  final int servings;
  final double extraCosts;
  final double taxPercent;
  final DateTime createdAt;

  double get ingredientTotal => calculateIngredientTotal(ingredients);

  double get subtotal => ingredientTotal + extraCosts;

  double get taxAmount => subtotal * taxPercent / 100;

  double get totalCost => subtotal + taxAmount;

  double get costPerServing => totalCost / servings;

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'ingredients': ingredients.map((item) => item.toJson()).toList(),
    'servings': servings,
    'extraCosts': extraCosts,
    'taxPercent': taxPercent,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MealCalculation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final ingredients = json['ingredients'];
    final servings = json['servings'];
    final extraCosts = json['extraCosts'];
    final taxPercent = json['taxPercent'];
    final createdAt = json['createdAt'];

    if (id is! String ||
        name is! String ||
        ingredients is! List ||
        servings is! int ||
        servings <= 0 ||
        extraCosts is! num ||
        !extraCosts.isFinite ||
        extraCosts < 0 ||
        taxPercent is! num ||
        !taxPercent.isFinite ||
        taxPercent < 0 ||
        createdAt is! String) {
      throw const FormatException('Saved meal data is invalid.');
    }

    return MealCalculation(
      id: id,
      name: name,
      ingredients: ingredients
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Saved ingredient data is invalid.');
            }
            return Ingredient.fromJson(item);
          })
          .toList(growable: false),
      servings: servings,
      extraCosts: extraCosts.toDouble(),
      taxPercent: taxPercent.toDouble(),
      createdAt: DateTime.parse(createdAt),
    );
  }
}

double calculateIngredientTotal(Iterable<Ingredient> ingredients) {
  return ingredients.fold<double>(0, (total, item) => total + item.totalCost);
}

double calculateCostPerServing({
  required double totalMealCost,
  required int servings,
}) {
  if (!totalMealCost.isFinite || totalMealCost < 0) {
    throw ArgumentError.value(totalMealCost, 'totalMealCost');
  }
  if (servings <= 0) {
    throw ArgumentError.value(
      servings,
      'servings',
      'Must be greater than zero.',
    );
  }
  return totalMealCost / servings;
}
