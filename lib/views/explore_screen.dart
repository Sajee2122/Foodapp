import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../view_models/recipe_view_model.dart';
import 'recipe_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.loadRecipes, this.userId});

  final Future<List<Recipe>> Function() loadRecipes;
  final String? userId;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<List<Recipe>> recipes;
  String search = '';
  String? category;

  @override
  void initState() {
    super.initState();
    recipes = widget.loadRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Recipe>>(
      future: recipes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load recipes.'),
                TextButton(
                  onPressed: () =>
                      setState(() => recipes = widget.loadRecipes()),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final catalog = snapshot.requireData;
        final categories =
            catalog.map((recipe) => recipe.category).toSet().toList()..sort();
        final results = const RecipeViewModel().filter(
          catalog,
          search,
          category,
        );

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Explore recipes',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search by recipe name',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: category == null,
                  onSelected: (_) => setState(() => category = null),
                ),
                for (final meal in categories)
                  ChoiceChip(
                    label: Text(meal),
                    selected: category == meal,
                    onSelected: (selected) =>
                        setState(() => category = selected ? meal : null),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (results.isEmpty)
              Text(
                catalog.isEmpty
                    ? 'No recipes are available yet.'
                    : 'No recipes match your search or category.',
              ),
            for (final recipe in results)
              Card(
                child: ListTile(
                  title: Text(recipe.name),
                  subtitle: Text(
                    '${recipe.category} · ${recipe.prepMinutes} min prep',
                  ),
                  trailing: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecipeDetailsScreen(
                          recipe: recipe,
                          userId: widget.userId,
                        ),
                      ),
                    ),
                    child: const Text('View recipe'),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
