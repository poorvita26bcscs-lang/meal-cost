import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'providers/meal_calculator_controller.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'services/meal_history_store.dart';
import 'theme/app_theme.dart';

class MealCostApp extends StatefulWidget {
  const MealCostApp({super.key});

  @override
  State<MealCostApp> createState() => _MealCostAppState();
}

class _MealCostAppState extends State<MealCostApp> {
  late final MealCalculatorController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = MealCalculatorController(MealHistoryStore());
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        controller: _controller,
        onCalculate: () => setState(() => _selectedIndex = 1),
        onHistory: () => setState(() => _selectedIndex = 2),
      ),
      CalculatorScreen(controller: _controller),
      HistoryScreen(controller: _controller),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'MealCost',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Calculator',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Guide',
            ),
          ],
        ),
      ),
    );
  }
}
