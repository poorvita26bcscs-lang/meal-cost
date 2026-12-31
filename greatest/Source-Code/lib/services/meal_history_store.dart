import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_calculation.dart';

class MealHistoryStore {
  static const _storageKey = 'saved_meal_calculations';

  Future<List<MealCalculation>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return [];

    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Saved meal history is not a list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid entry in saved meal history.');
      }
      return MealCalculation.fromJson(item);
    }).toList();
  }

  Future<void> save(List<MealCalculation> meals) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(meals.map((meal) => meal.toJson()).toList()),
    );
    if (!saved) throw StateError('The device did not save meal history.');
  }
}
