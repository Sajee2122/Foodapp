import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../repositories/download_repository.dart';
import '../widgets/favorite_button.dart';
import '../widgets/nutrition_summary_card.dart';

class RecipeDetailsScreen extends StatelessWidget {
  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
    this.downloaded = false,
    this.userId,
  });

  final Recipe recipe;
  final bool downloaded;
  final String? userId;

  Future<void> download(BuildContext context) async {
    String message;
    try {
      await DownloadRepository().save(recipe);
      message = 'Recipe downloaded.';
    } catch (_) {
      message = 'Could not download recipe. Try again.';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleLarge;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe details'),
        actions: [
          if (!downloaded && recipe.id != null)
            FavoriteButton(
              recipe: recipe,
              recipeId: recipe.id!,
              userId: userId,
            ),
          if (!downloaded)
            IconButton(
              tooltip: 'Download Recipe',
              onPressed: () => download(context),
              icon: const Icon(Icons.download),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              recipe.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${recipe.prepMinutes} min prep · ${recipe.servings} servings',
            ),
            const SizedBox(height: 20),
            NutritionSummaryCard(nutrition: recipe.nutrition),
            if (recipe.nutritionSource case final source?) ...[
              const SizedBox(height: 8),
              Text(source),
            ],
            const SizedBox(height: 20),
            Text('Allergens', style: heading),
            const SizedBox(height: 8),
            Text('Contains ${recipe.allergens.join(', ')}.'),
            const SizedBox(height: 20),
            Text('Ingredients', style: heading),
            const SizedBox(height: 8),
            for (final ingredient in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(ingredient),
              ),
            const SizedBox(height: 12),
            Text('Cooking steps', style: heading),
            const SizedBox(height: 8),
            for (var index = 0; index < recipe.steps.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('${index + 1}. ${recipe.steps[index]}'),
              ),
          ],
        ),
      ),
    );
  }
}
