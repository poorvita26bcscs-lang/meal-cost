import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meal_cost_calculator/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App shell renders navigation and meal dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MealCostApp());
    await tester.pumpAndSettle();
    expect(find.text('MealCost'), findsOneWidget);
    expect(find.text('Good food,\nthoughtful spending.'), findsOneWidget);
    expect(find.text('Calculate meal'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your recipes start here'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Your recipes start here'), findsOneWidget);
    expect(find.text('Calculator'), findsOneWidget);
    expect(find.text('Saved meals'), findsNothing);
    expect(find.text('Guide'), findsOneWidget);
  });

  testWidgets('Calculator tab shows ingredient and cost inputs', (
    tester,
  ) async {
    await tester.pumpWidget(const MealCostApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculator').last);
    await tester.pumpAndSettle();

    expect(find.text('Build your recipe'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cost per serving · 4 servings'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Cost per serving · 4 servings'), findsOneWidget);
  });

  testWidgets('Home hero opens the calculator', (tester) async {
    await tester.pumpWidget(const MealCostApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate meal'));
    await tester.pumpAndSettle();

    expect(find.text('Build your recipe'), findsOneWidget);
  });
}
