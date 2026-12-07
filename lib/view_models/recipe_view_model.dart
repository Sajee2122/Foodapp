import '../models/recipe.dart';

class RecipeViewModel {
  const RecipeViewModel();

  List<Recipe> filter(List<Recipe> recipes, String search, String? category) {
    final query = search.trim().toLowerCase();
    return recipes.where((recipe) {
      return recipe.name.toLowerCase().contains(query) &&
          (category == null || recipe.category == category);
    }).toList();
  }

  Recipe get sampleRecipe => const Recipe(
    name: 'Banana Yogurt Oats',
    servings: 2,
    prepMinutes: 10,
    ingredients: [
      '80 g rolled oats',
      '200 g plain nonfat Greek yogurt',
      '120 g banana, peeled',
    ],
    steps: [
      'Slice the banana into rounds.',
      'Stir the oats and yogurt together in a mixing bowl.',
      'Divide the mixture evenly between two bowls and top with banana.',
    ],
    allergens: ['Milk'],
    nutrition: Nutrition(
      calories: 264,
      proteinGrams: 16,
      carbsGrams: 44,
      fatGrams: 3,
      fiberGrams: 6,
      sodiumMilligrams: 38,
    ),
  );
}
