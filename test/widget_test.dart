import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_app/main.dart';

void main() {
  testWidgets('Explore opens the sample recipe and its details', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'missing recipe');
    await tester.pumpAndSettle();
    expect(
      find.text('No recipes match your search or category.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'BANANA');
    await tester.tap(find.text('Breakfast').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View recipe'));
    await tester.pumpAndSettle();

    expect(find.text('Banana Yogurt Oats'), findsOneWidget);
    expect(find.textContaining('2 servings'), findsOneWidget);
    expect(find.text('Estimated per serving'), findsOneWidget);
    for (final label in [
      'Calories',
      'Protein',
      'Carbs',
      'Fat',
      'Fiber',
      'Sodium',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    final details = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text(
        '3. Divide the mixture evenly between two bowls and top with banana.',
      ),
      150,
      scrollable: details,
    );
    expect(find.text('Contains Milk.'), findsOneWidget);
    expect(find.text('80 g rolled oats'), findsOneWidget);
    expect(find.text('1. Slice the banana into rounds.'), findsOneWidget);
    expect(
      find.text('2. Stir the oats and yogurt together in a mixing bowl.'),
      findsOneWidget,
    );
  });

  testWidgets('Users can open all three tabs', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Explore recipes'), findsOneWidget);

    final navigation = find.byType(NavigationBar);
    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Saved')),
    );
    await tester.pumpAndSettle();
    expect(find.text('No saved recipes yet'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Account')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your account'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Explore')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Explore recipes'), findsOneWidget);
  });
}
