import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../repositories/favorites_repository.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.recipe,
    required this.recipeId,
    this.userId,
  });

  final Recipe recipe;
  final String recipeId;
  final String? userId;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final repository = FavoritesRepository(widget.userId!);
  late final saved = repository.watchSaved(widget.recipeId);
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    if (widget.userId == null) {
      return IconButton(
        tooltip: 'Sign in to bookmark',
        icon: const Icon(Icons.bookmark_outline),
        onPressed: () =>
            showMessage('Open the Account tab to sign in and save favorites.'),
      );
    }

    return StreamBuilder<bool>(
      stream: saved,
      builder: (context, snapshot) {
        final isSaved = snapshot.data ?? false;
        return IconButton(
          tooltip: isSaved ? 'Remove bookmark' : 'Bookmark recipe',
          icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_outline),
          onPressed: busy || !snapshot.hasData ? null : () => toggle(isSaved),
        );
      },
    );
  }

  Future<void> toggle(bool isSaved) async {
    setState(() => busy = true);
    try {
      await repository.setSaved(widget.recipeId, widget.recipe, !isSaved);
    } catch (_) {
      if (mounted) showMessage('Could not update favorites. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
