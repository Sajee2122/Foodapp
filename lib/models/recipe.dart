class Recipe {
  const Recipe({
    required this.name,
    this.id,
    this.nutritionSource,
    this.category = 'Breakfast',
    required this.servings,
    required this.prepMinutes,
    required this.ingredients,
    required this.steps,
    required this.allergens,
    required this.nutrition,
  });

  factory Recipe.fromMap(Map<String, dynamic> data) {
    final nutrition = data['nutrition'];
    if (nutrition is! Map<String, dynamic>) {
      throw const FormatException('Missing or invalid nutrition');
    }

    return Recipe(
      name: _readText(data, 'name'),
      id: _readOptionalText(data, 'id'),
      nutritionSource: _readOptionalText(data, 'nutritionSource'),
      category: _readText(data, 'category'),
      servings: _readNumber(data, 'servings', minimum: 1),
      prepMinutes: _readNumber(data, 'prepMinutes'),
      ingredients: _readList(data, 'ingredients'),
      steps: _readList(data, 'steps'),
      allergens: _readList(data, 'allergens', allowEmpty: true),
      nutrition: Nutrition(
        calories: _readNumber(nutrition, 'calories'),
        proteinGrams: _readNumber(nutrition, 'proteinGrams'),
        carbsGrams: _readNumber(nutrition, 'carbsGrams'),
        fatGrams: _readNumber(nutrition, 'fatGrams'),
        fiberGrams: _readNumber(nutrition, 'fiberGrams'),
        sodiumMilligrams: _readNumber(nutrition, 'sodiumMilligrams'),
      ),
    );
  }

  static String _readText(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing or invalid $key');
    }
    return value.trim();
  }

  static String? _readOptionalText(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value == null || value is String) return value as String?;
    throw FormatException('Invalid $key');
  }

  static int _readNumber(
    Map<String, dynamic> data,
    String key, {
    int minimum = 0,
  }) {
    final value = data[key];
    if (value is! int || value < minimum) {
      throw FormatException('Missing or invalid $key');
    }
    return value;
  }

  static List<String> _readList(
    Map<String, dynamic> data,
    String key, {
    bool allowEmpty = false,
  }) {
    final value = data[key];
    if (value is! List || (!allowEmpty && value.isEmpty)) {
      throw FormatException('Missing or invalid $key');
    }
    return [
      for (final item in value)
        if (item is String && item.trim().isNotEmpty)
          item.trim()
        else
          throw FormatException('Invalid item in $key'),
    ];
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category': category,
    'servings': servings,
    'prepMinutes': prepMinutes,
    'ingredients': ingredients,
    'steps': steps,
    'allergens': allergens,
    'nutritionSource': nutritionSource,
    'nutrition': {
      'calories': nutrition.calories,
      'proteinGrams': nutrition.proteinGrams,
      'carbsGrams': nutrition.carbsGrams,
      'fatGrams': nutrition.fatGrams,
      'fiberGrams': nutrition.fiberGrams,
      'sodiumMilligrams': nutrition.sodiumMilligrams,
    },
  };

  final String? id;
  final String? nutritionSource;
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
