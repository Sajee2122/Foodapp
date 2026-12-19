import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

class DownloadRepository {
  static const prefix = 'recipe_download:';

  Future<void> save(Recipe recipe) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      '$prefix${recipe.id ?? recipe.name}',
      jsonEncode(recipe.toMap()),
    );
    if (!saved) throw StateError('Could not save recipe');
  }

  Future<void> remove(Recipe recipe) async {
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(
      '$prefix${recipe.id ?? recipe.name}',
    );
    if (!removed) throw StateError('Could not remove recipe');
  }

  Future<List<Recipe>> load() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final recipes = [
      for (final key in preferences.getKeys().where(
        (key) => key.startsWith(prefix),
      ))
        Recipe.fromMap(
          jsonDecode(preferences.getString(key)!) as Map<String, dynamic>,
        ),
    ];
    return recipes..sort((a, b) => a.name.compareTo(b.name));
  }
}
