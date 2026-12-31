class Ingredient {
  const Ingredient({
    required this.name,
    required this.pricePerUnit,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final double pricePerUnit;
  final double quantity;
  final String unit;

  double get totalCost => pricePerUnit * quantity;

  Map<String, Object> toJson() => {
    'name': name,
    'pricePerUnit': pricePerUnit,
    'quantity': quantity,
    'unit': unit,
  };

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final price = json['pricePerUnit'];
    final quantity = json['quantity'];
    final unit = json['unit'];

    if (name is! String ||
        name.trim().isEmpty ||
        price is! num ||
        !price.isFinite ||
        price < 0 ||
        quantity is! num ||
        !quantity.isFinite ||
        quantity <= 0 ||
        unit is! String ||
        unit.isEmpty) {
      throw const FormatException('Saved ingredient data is invalid.');
    }

    return Ingredient(
      name: name,
      pricePerUnit: price.toDouble(),
      quantity: quantity.toDouble(),
      unit: unit,
    );
  }
}
