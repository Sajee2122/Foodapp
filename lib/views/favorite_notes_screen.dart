import 'package:material_ui/material_ui.dart';

import '../repositories/favorites_repository.dart';

class FavoriteNotesScreen extends StatefulWidget {
  const FavoriteNotesScreen({super.key, required this.userId});

  final String userId;

  @override
  State<FavoriteNotesScreen> createState() => _FavoriteNotesScreenState();
}

class _FavoriteNotesScreenState extends State<FavoriteNotesScreen> {
  late final repository = FavoritesRepository(widget.userId);
  late final notes = repository.watchNotes();
  bool saving = false;

  Future<void> editNote(String id, String name, String note) async {
    var draft = note;
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: TextFormField(
          initialValue: note,
          decoration: const InputDecoration(labelText: 'Personal note'),
          maxLength: 300,
          minLines: 2,
          maxLines: 4,
          onChanged: (value) => draft = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draft.trim()),
            child: const Text('Save note'),
          ),
        ],
      ),
    );
    if (!mounted || updated == null || updated == note) return;

    setState(() => saving = true);
    try {
      await repository.updateNote(id, updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the note. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Notes')),
      body: SafeArea(
        child: StreamBuilder(
          stream: notes,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load your notes.'));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final favorites = snapshot.requireData;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (saving) const LinearProgressIndicator(),
                if (favorites.isEmpty)
                  const Text('Bookmark a recipe to add a personal note.'),
                for (final favorite in favorites)
                  Card(
                    child: ListTile(
                      title: Text(favorite.name),
                      subtitle: Text(
                        favorite.note.isEmpty ? 'Add a note' : favorite.note,
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      enabled: !saving,
                      onTap: () =>
                          editNote(favorite.id, favorite.name, favorite.note),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
