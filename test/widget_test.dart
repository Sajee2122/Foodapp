import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_app/main.dart';

void main() {
  testWidgets('Users can open all three tabs', (tester) async {
    await tester.pumpWidget(const MyApp());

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
