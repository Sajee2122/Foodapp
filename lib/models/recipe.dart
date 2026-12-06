class Recipe {
  const Recipe({
    required this.name,
    required this.servings,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    required this.allergens,
    required this.nutrition,
  });

  final String name;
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
