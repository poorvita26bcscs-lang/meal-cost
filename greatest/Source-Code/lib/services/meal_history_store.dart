import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_calculation.dart';

class MealHistoryStore {
  static const _key = 'meal_cost_history_v1';

  Future<List<MealCalculation>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Saved history data is invalid.');
    }

    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Saved history entry is invalid.');
      }
      return MealCalculation.fromJson(item);
    }).toList();
  }

  Future<void> save(List<MealCalculation> meals) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(meals.map((meal) => meal.toJson()).toList()),
    );
    if (!saved) throw StateError('Meal history could not be saved.');
  }
}
