import '../utils/currency.dart' as currency;

class MealIngredient {
  const MealIngredient({required this.name, required this.cost});

  final String name;
  final double cost;

  Map<String, Object> toJson() => {'name': name, 'cost': cost};

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final cost = json['cost'];
    if (name is! String || cost is! num || cost < 0) {
      throw const FormatException('Invalid ingredient in saved meal.');
    }
    return MealIngredient(name: name, cost: cost.toDouble());
  }
}

class MealCalculation {
  const MealCalculation({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.servings,
    required this.extraCosts,
    required this.taxPercent,
    required this.currencyCode,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<MealIngredient> ingredients;
  final int servings;
  final double extraCosts;
  final double taxPercent;
  final String currencyCode;
  final DateTime createdAt;

  double get ingredientTotal =>
      ingredients.fold(0, (total, ingredient) => total + ingredient.cost);

  double get subtotal => ingredientTotal + extraCosts;

  double get taxAmount => subtotal * taxPercent / 100;

  double get totalCost => subtotal + taxAmount;

  double get costPerServing => servings > 0 ? totalCost / servings : 0;

  String get currencySymbol => currency.currencySymbol(currencyCode);

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'ingredients': ingredients
        .map((ingredient) => ingredient.toJson())
        .toList(),
    'servings': servings,
    'extraCosts': extraCosts,
    'taxPercent': taxPercent,
    'currencyCode': currencyCode,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MealCalculation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final ingredients = json['ingredients'];
    final servings = json['servings'];
    final extraCosts = json['extraCosts'];
    final taxPercent = json['taxPercent'];
    final currencyCode = json['currencyCode'];
    final createdAt = json['createdAt'];
    if (id is! String ||
        name is! String ||
        ingredients is! List ||
        servings is! int ||
        servings <= 0 ||
        extraCosts is! num ||
        extraCosts < 0 ||
        taxPercent is! num ||
        taxPercent < 0 ||
        currencyCode is! String ||
        createdAt is! String) {
      throw const FormatException('Invalid saved meal.');
    }

    return MealCalculation(
      id: id,
      name: name,
      ingredients: ingredients
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Invalid ingredient in saved meal.');
            }
            return MealIngredient.fromJson(item);
          })
          .toList(growable: false),
      servings: servings,
      extraCosts: extraCosts.toDouble(),
      taxPercent: taxPercent.toDouble(),
      currencyCode: currencyCode,
      createdAt: DateTime.parse(createdAt),
    );
  }
}
