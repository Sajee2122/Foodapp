import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../repositories/download_repository.dart';
import '../repositories/recipe_repository.dart';
import 'recipe_details_screen.dart';

class DownloadsSection extends StatefulWidget {
  const DownloadsSection({super.key});

  @override
  State<DownloadsSection> createState() => _DownloadsSectionState();
}

class _DownloadsSectionState extends State<DownloadsSection> {
  final repository = DownloadRepository();
  late Future<List<Recipe>> downloads = repository.load();
  bool busy = false;

  Future<void> updateDownload(Recipe recipe, {required bool refresh}) async {
    setState(() => busy = true);
    String message;
    try {
      if (refresh) {
        final latest = await RecipeRepository().loadRecipe(recipe.id!);
        await repository.save(latest);
        message = 'Recipe refreshed.';
      } else {
        await repository.remove(recipe);
        message = 'Download removed.';
      }
      if (mounted) {
        setState(() {
          downloads = repository.load();
        });
      }
    } catch (_) {
      message = refresh
          ? 'Could not refresh recipe. Check your connection and try again.'
          : 'Could not remove download. Try again.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (busy) const LinearProgressIndicator(),
        FutureBuilder<List<Recipe>>(
          future: downloads,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Could not open downloads.');
            }
            if (!snapshot.hasData) return const LinearProgressIndicator();
            final recipes = snapshot.requireData;
            if (recipes.isEmpty) {
              return const Text('No downloaded recipes yet.');
            }
            return Column(
              children: [
                for (final recipe in recipes)
                  Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          title: Text(recipe.name),
                          leading: const Icon(Icons.download_done),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RecipeDetailsScreen(
                                recipe: recipe,
                                downloaded: true,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              if (recipe.id != null)
                                TextButton.icon(
                                  onPressed: busy
                                      ? null
                                      : () => updateDownload(
                                          recipe,
                                          refresh: true,
                                        ),
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Refresh'),
                                ),
                              TextButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => updateDownload(
                                        recipe,
                                        refresh: false,
                                      ),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Remove download'),
                              ),
                            ],
                          ),
                        ),
                      ],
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
