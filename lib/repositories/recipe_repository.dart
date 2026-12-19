import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';

class InvalidRecipeCatalog implements Exception {
  const InvalidRecipeCatalog();
}

class RecipeRepository {
  Future<List<Recipe>> loadRecipes() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('recipes')
        .get();
    return decodeCatalog(
      snapshot.docs.map((document) => {...document.data(), 'id': document.id}),
    );
  }

  static List<Recipe> decodeCatalog(Iterable<Map<String, dynamic>> documents) {
    final recipes = <Recipe>[];
    var hasInvalidRecipe = false;
    for (final data in documents) {
      try {
        recipes.add(Recipe.fromMap(data));
      } on FormatException {
        hasInvalidRecipe = true;
      }
    }
    if (recipes.isEmpty && hasInvalidRecipe) throw const InvalidRecipeCatalog();
    return recipes;
  }
}
