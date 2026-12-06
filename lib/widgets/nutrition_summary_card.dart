import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';

class NutritionSummaryCard extends StatelessWidget {
  const NutritionSummaryCard({super.key, required this.nutrition});

  final Nutrition nutrition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nutrients = [
      ('Calories', '${nutrition.calories} kcal'),
      ('Protein', '${nutrition.proteinGrams} g'),
      ('Carbs', '${nutrition.carbsGrams} g'),
      ('Fat', '${nutrition.fatGrams} g'),
      ('Fiber', '${nutrition.fiberGrams} g'),
      ('Sodium', '${nutrition.sodiumMilligrams} mg'),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nutrition', style: theme.textTheme.titleLarge),
            const Text('Estimated per serving'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, value) in nutrients)
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label),
                        Text(
                          value,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
