import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';

class RecipeRepository {
  Future<List<Recipe>> loadRecipes() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('recipes')
        .get();
    return snapshot.docs
        .map(
          (document) => Recipe.fromMap({...document.data(), 'id': document.id}),
        )
        .toList();
  }
}
