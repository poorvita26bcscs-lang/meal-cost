import 'package:flutter/foundation.dart';

import '../models/meal_calculation.dart';
import '../services/meal_history_store.dart';

class MealCostController extends ChangeNotifier {
  MealCostController(this._store);

  final MealHistoryStore _store;
  List<MealCalculation> meals = [];
  bool isLoading = true;
  String? errorMessage;
  bool _loadFailed = false;
  Future<void>? _loadFuture;

  Future<void> load() => _loadFuture ??= _load();

  Future<void> _load() async {
    try {
      meals = await _store.load();
      meals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (error) {
      _loadFailed = true;
      errorMessage = 'Saved meal history could not be loaded: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save(MealCalculation meal) async {
    await load();
    if (_loadFailed) return false;

    final updated = [meal, ...meals];
    try {
      await _store.save(updated);
      meals = updated;
      errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = 'Meal could not be saved: $error';
      notifyListeners();
      return false;
    }
  }

  Future<bool> delete(String id) async {
    await load();
    if (_loadFailed) return false;

    final updated = meals.where((meal) => meal.id != id).toList();
    try {
      await _store.save(updated);
      meals = updated;
      errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = 'Meal could not be deleted: $error';
      notifyListeners();
      return false;
    }
  }
}
