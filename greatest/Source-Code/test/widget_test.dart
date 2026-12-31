import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meal_cost_calculator/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home renders title and mobile navigation', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MealCostApplication());
    await tester.pumpAndSettle();

    expect(find.text('Meal Cost Calculator'), findsOneWidget);
    expect(find.text('Good food,\nthoughtful spending.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wide layout uses navigation rail', (tester) async {
    _setViewport(tester, const Size(1200, 900));

    await tester.pumpWidget(const MealCostApplication());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ingredient add validates required fields', (tester) async {
    _setViewport(tester, const Size(390, 844));
    await _openCalculator(tester);

    await tester.drag(_calculatorScrollable(), const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add ingredient'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an ingredient name.'), findsOneWidget);
    expect(find.text('Enter a valid price.'), findsOneWidget);
    expect(find.text('Enter an amount above zero.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ingredients can be added, edited, removed, and cleared', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _openCalculator(tester);
    await _enterAndAddIngredient(
      tester,
      name: 'Tomato',
      price: '30',
      quantity: '2',
    );
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('₹60.00'), findsNWidgets(2));

    final editButton = find.byTooltip('Edit Tomato');
    await tester.scrollUntilVisible(
      editButton,
      160,
      scrollable: _calculatorScrollable(),
    );
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    final dialogName = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogName.first, 'Cherry tomato');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Cherry tomato'), findsOneWidget);

    final removeButton = find.byTooltip('Remove Cherry tomato');
    await tester.scrollUntilVisible(
      removeButton,
      160,
      scrollable: _calculatorScrollable(),
    );
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(find.text('Cherry tomato'), findsNothing);

    await _enterAndAddIngredient(
      tester,
      name: 'Spinach',
      price: '25',
      quantity: '1',
    );
    final clearButton = find.byTooltip('Clear all ingredients');
    await tester.scrollUntilVisible(
      clearButton,
      160,
      scrollable: _calculatorScrollable(),
    );
    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Added ingredients will appear here.'),
      120,
      scrollable: _calculatorScrollable(),
    );
    expect(find.text('Added ingredients will appear here.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Calculator opens result and saves meal to local history', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _openCalculator(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meal name'),
      'Rice bowl',
    );
    await _enterAndAddIngredient(
      tester,
      name: 'Rice',
      price: '100',
      quantity: '0.5',
    );

    await tester.drag(_calculatorScrollable(), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate meal cost'));
    await tester.pumpAndSettle();

    expect(find.text('Rice bowl'), findsOneWidget);
    expect(find.text('₹50.00'), findsNWidgets(3));
    expect(find.text('₹12.50'), findsOneWidget);

    await tester.tap(find.text('Save meal to history'));
    await tester.pumpAndSettle();
    expect(find.text('Saved to history'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('Rice bowl'), findsOneWidget);

    await tester.tap(find.text('Rice bowl'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete meal'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved meals yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reset clears calculator inputs and ingredient rows', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _openCalculator(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Meal name'),
      'Lunch',
    );
    await _enterAndAddIngredient(
      tester,
      name: 'Potato',
      price: '20',
      quantity: '2',
    );

    await tester.tap(find.text('Reset').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Reset'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Added ingredients will appear here.'),
      120,
      scrollable: _calculatorScrollable(),
    );
    expect(find.text('Added ingredients will appear here.'), findsOneWidget);
    await tester.drag(_calculatorScrollable(), const Offset(0, 1000));
    await tester.pumpAndSettle();
    final mealName = find.widgetWithText(TextFormField, 'Meal name');
    expect(tester.widget<TextFormField>(mealName).controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openCalculator(WidgetTester tester) async {
  await tester.pumpWidget(const MealCostApplication());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Calculator').last);
  await tester.pumpAndSettle();
}

Future<void> _enterAndAddIngredient(
  WidgetTester tester, {
  required String name,
  required String price,
  required String quantity,
}) async {
  final nameField = find.widgetWithText(TextFormField, 'Ingredient name');
  await tester.scrollUntilVisible(
    nameField,
    160,
    scrollable: _calculatorScrollable(),
  );
  await tester.enterText(nameField, name);

  final priceField = find.widgetWithText(TextFormField, 'Price per unit');
  await tester.scrollUntilVisible(
    priceField,
    160,
    scrollable: _calculatorScrollable(),
  );
  await tester.enterText(priceField, price);

  final quantityField = find.widgetWithText(TextFormField, 'Quantity used');
  await tester.scrollUntilVisible(
    quantityField,
    160,
    scrollable: _calculatorScrollable(),
  );
  await tester.enterText(quantityField, quantity);

  await tester.drag(_calculatorScrollable(), const Offset(0, -320));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add ingredient'));
  await tester.pumpAndSettle();
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _calculatorScrollable() => find
    .descendant(
      of: find.byKey(const Key('calculator-scroll-view')),
      matching: find.byType(Scrollable),
    )
    .first;
