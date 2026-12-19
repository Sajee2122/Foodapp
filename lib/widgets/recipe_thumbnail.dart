import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';

class RecipeThumbnail extends StatelessWidget {
  const RecipeThumbnail({super.key, required this.recipe});

  final Recipe recipe;

  static const imageNames = {
    'banana-yogurt-oats',
    'apple-yogurt-parfait',
    'banana-apple-yogurt-cup',
    'chickpea-apple-salad',
    'warm-chickpea-mash',
  };

  @override
  Widget build(BuildContext context) {
    final id = recipe.id ?? recipe.name.toLowerCase().replaceAll(' ', '-');
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Icon(
        Icons.restaurant_menu,
        color: Theme.of(context).colorScheme.primary,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        height: 96,
        child: !imageNames.contains(id)
            ? placeholder
            : Image.asset(
                'assets/recipes/$id.png',
                fit: BoxFit.cover,
                cacheWidth: 240,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
