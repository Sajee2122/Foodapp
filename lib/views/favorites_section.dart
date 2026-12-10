import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../repositories/favorites_repository.dart';
import 'recipe_details_screen.dart';

class FavoritesSection extends StatefulWidget {
  const FavoritesSection({required this.userId, super.key});

  final String userId;

  @override
  State<FavoritesSection> createState() => _FavoritesSectionState();
}

class _FavoritesSectionState extends State<FavoritesSection> {
  late final favorites = FavoritesRepository(widget.userId).watchFavorites();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Favorites', style: Theme.of(context).textTheme.titleLarge),
        StreamBuilder<List<Recipe>>(
          stream: favorites,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not load favorites.');
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            final recipes = snapshot.requireData;
            if (recipes.isEmpty) return const Text('No saved recipes yet');
            return Column(
              children: [
                for (final recipe in recipes)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text(recipe.name),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecipeDetailsScreen(
                            recipe: recipe,
                            userId: widget.userId,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
