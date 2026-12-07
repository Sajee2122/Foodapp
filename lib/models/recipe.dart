class Recipe {
  const Recipe({
    required this.name,
    this.category = 'Breakfast',
    required this.servings,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    required this.allergens,
    required this.nutrition,
  });

  factory Recipe.fromMap(Map<String, dynamic> data) {
    final nutrition = data['nutrition'] as Map<String, dynamic>;
    return Recipe(
      name: data['name'] as String,
      category: data['category'] as String,
      servings: data['servings'] as int,
      prepMinutes: data['prepMinutes'] as int,
      ingredients: List<String>.from(data['ingredients'] as List),
      steps: List<String>.from(data['steps'] as List),
      allergens: List<String>.from(data['allergens'] as List),
      nutrition: Nutrition(
        calories: nutrition['calories'] as int,
        proteinGrams: nutrition['proteinGrams'] as int,
        carbsGrams: nutrition['carbsGrams'] as int,
        fatGrams: nutrition['fatGrams'] as int,
        fiberGrams: nutrition['fiberGrams'] as int,
        sodiumMilligrams: nutrition['sodiumMilligrams'] as int,
      ),
    );
  }

  final String name;
  final String category;
  final int servings;
  final int prepMinutes;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> allergens;
  final Nutrition nutrition;
}

class Nutrition {
  const Nutrition({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.fiberGrams,
    required this.sodiumMilligrams,
  });

  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final int fiberGrams;
  final int sodiumMilligrams;
}
