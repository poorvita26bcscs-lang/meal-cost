import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/meal_cost_controller.dart';
import 'services/meal_history_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MealCostApplication());
}

class MealCostApplication extends StatefulWidget {
  const MealCostApplication({super.key});

  @override
  State<MealCostApplication> createState() => _MealCostApplicationState();
}

class _MealCostApplicationState extends State<MealCostApplication> {
  late final MealCostController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MealCostController(MealHistoryStore());
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Cost Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: MealCostShell(controller: _controller),
    );
  }
}
