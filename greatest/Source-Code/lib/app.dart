import 'package:material_ui/material_ui.dart';

import 'providers/meal_cost_controller.dart';
import 'screens/calculator_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';

class MealCostShell extends StatefulWidget {
  const MealCostShell({super.key, required this.controller});

  final MealCostController controller;

  @override
  State<MealCostShell> createState() => _MealCostShellState();
}

class _MealCostShellState extends State<MealCostShell> {
  int _selectedIndex = 0;

  void _selectCalculator() => setState(() => _selectedIndex = 1);
  void _selectHistory() => setState(() => _selectedIndex = 2);

  @override
  Widget build(BuildContext context) {
    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Icons.calculate_outlined),
        selectedIcon: Icon(Icons.calculate_rounded),
        label: 'Calculator',
      ),
      const NavigationDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history_rounded),
        label: 'History',
      ),
      const NavigationDestination(
        icon: Icon(Icons.menu_book_outlined),
        selectedIcon: Icon(Icons.menu_book_rounded),
        label: 'Guide',
      ),
    ];

    final pages = <Widget>[
      HomeScreen(
        controller: widget.controller,
        onCalculate: _selectCalculator,
        onHistory: _selectHistory,
      ),
      CalculatorScreen(controller: widget.controller),
      HistoryScreen(controller: widget.controller),
      const GuideScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final content = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
        );

        return Scaffold(
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                      labelType: NavigationRailLabelType.all,
                      groupAlignment: -0.78,
                      destinations: destinations
                          .map(
                            (destination) => NavigationRailDestination(
                              icon: destination.icon,
                              selectedIcon: destination.selectedIcon,
                              label: Text(destination.label),
                            ),
                          )
                          .toList(),
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: content),
                  ],
                )
              : SafeArea(child: content),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  destinations: destinations,
                ),
        );
      },
    );
  }
}
