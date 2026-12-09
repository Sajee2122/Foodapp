import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../repositories/download_repository.dart';
import 'recipe_details_screen.dart';

class DownloadsSection extends StatefulWidget {
  const DownloadsSection({super.key});

  @override
  State<DownloadsSection> createState() => _DownloadsSectionState();
}

class _DownloadsSectionState extends State<DownloadsSection> {
  late final downloads = DownloadRepository().load();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Downloads', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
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
                    child: ListTile(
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
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
