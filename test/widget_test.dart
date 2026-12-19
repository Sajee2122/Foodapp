import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_app/main.dart';
import 'package:food_app/models/recipe.dart';
import 'package:food_app/repositories/download_repository.dart';
import 'package:food_app/repositories/recipe_repository.dart';
import 'package:food_app/views/downloads_screen.dart';
import 'package:food_app/view_models/account_view_model.dart';

void main() {
  testWidgets('Failed refresh keeps an offline recipe and removal persists', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final sample = (await loadSampleRecipes()).single;
    final recipe = Recipe.fromMap({
      ...sample.toMap(),
      'id': 'banana-yogurt-oats',
    });
    await DownloadRepository().save(recipe);

    await tester.pumpWidget(const MaterialApp(home: DownloadsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not refresh recipe'), findsOneWidget);
    expect(find.text(recipe.name), findsOneWidget);
    await tester.tap(find.text('Remove download'));
    await tester.pumpAndSettle();
    expect(find.text('No downloaded recipes yet.'), findsOneWidget);
    expect(await DownloadRepository().load(), isEmpty);
  });

  testWidgets('Unexpected account failure shows a friendly message', (
    tester,
  ) async {
    final auth = TestAuth(failSignIn: true);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(MyApp(account: AccountViewModel(auth)));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'cook@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'test-password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Explore skips invalid recipes and reports an unusable catalog', (
    tester,
  ) async {
    final valid = (await loadSampleRecipes()).single.toMap();
    final wrongType = {...valid, 'servings': 'two', 'name': 'Broken recipe'};
    final missingNutrition = {...valid}..remove('nutrition');

    await tester.pumpWidget(
      MyApp(
        loadRecipes: () async => RecipeRepository.decodeCatalog([
          wrongType,
          valid,
          missingNutrition,
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Banana Yogurt Oats'), findsOneWidget);
    expect(find.text('Broken recipe'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MyApp(
        loadRecipes: () async =>
            RecipeRepository.decodeCatalog([wrongType, missingNutrition]),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('data is incomplete or invalid'),
      findsOneWidget,
    );
    expect(find.textContaining('Check your connection'), findsNothing);
  });

  testWidgets('Explore can retry a network error and show an empty catalog', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MyApp(
        loadRecipes: () async {
          if (attempts++ == 0) throw StateError('Network unavailable');
          return [];
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Check your connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No recipes are available yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recipe nutrition remains readable at 200% text size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('View recipe'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View recipe'));
    await tester.pumpAndSettle();
    for (final label in [
      'Calories',
      'Protein',
      'Carbs',
      'Fat',
      'Fiber',
      'Sodium',
    ]) {
      final text = find.text(label);
      await Scrollable.ensureVisible(tester.element(text), alignment: 0.5);
      await tester.pumpAndSettle();
      final bounds = tester.getRect(text);
      expect(bounds.left, greaterThanOrEqualTo(0));
      expect(bounds.right, lessThanOrEqualTo(320));
      expect(bounds.center.dy, inInclusiveRange(0, 640));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Downloaded recipe opens after restarting without a catalog', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('View recipe'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Download Recipe'));
    await tester.pumpAndSettle();
    expect(find.text('Recipe downloaded.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      MyApp(
        loadRecipes: () async {
          throw StateError('Airplane mode');
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();
    expect(find.text('Downloads'), findsOneWidget);
    await tester.tap(find.text('Banana Yogurt Oats'));
    await tester.pumpAndSettle();
    expect(find.text('Estimated per serving'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('80 g rolled oats'), 150);
    expect(find.text('80 g rolled oats'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('1. Slice the banana into rounds.'),
      150,
    );
    expect(find.text('1. Slice the banana into rounds.'), findsOneWidget);
  });

  testWidgets('Account supports sign-up, sign-out, sign-in and reset', (
    tester,
  ) async {
    final auth = TestAuth();
    addTearDown(auth.changes.close);
    await tester.pumpWidget(MyApp(account: AccountViewModel(auth)));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Explore recipes'), findsOneWidget);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    Future<void> enterCredentials() async {
      await tester.enterText(
        find.byType(TextFormField).first,
        'cook@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'test-password');
    }

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    await enterCredentials();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('cook@example.com'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await enterCredentials();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('cook@example.com'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'cook@example.com');
    await tester.tap(find.text('Send reset email'));
    await tester.pumpAndSettle();
    expect(auth.resetAddress, 'cook@example.com');
    expect(find.textContaining('a reset email will be sent'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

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

class TestAuth extends Fake implements FirebaseAuth {
  TestAuth({this.failSignIn = false});

  final bool failSignIn;
  final changes = StreamController<User?>.broadcast();
  String? resetAddress;

  @override
  User? currentUser;

  @override
  Stream<User?> authStateChanges() => changes.stream;

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) => signInWithEmailAndPassword(email: email, password: password);

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (failSignIn) throw StateError('Unexpected failure');
    currentUser = TestUser(email);
    changes.add(currentUser);
    return TestCredential();
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
    changes.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    resetAddress = email;
  }
}

class TestCredential extends Fake implements UserCredential {}

class TestUser extends Fake implements User {
  TestUser(this.email);

  @override
  String get uid => 'test-user';

  @override
  final String email;
}
