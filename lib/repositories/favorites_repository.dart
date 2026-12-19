import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/recipe.dart';

class FavoritesRepository {
  FavoritesRepository(String userId)
    : collection = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('favorites');

  final CollectionReference<Map<String, dynamic>> collection;

  Stream<List<Recipe>> watchFavorites() => collection
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map((doc) => Recipe.fromMap(doc.data())).toList(),
      );

  Stream<List<({String id, String name, String note})>> watchNotes() =>
      collection
          .orderBy('name')
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                (
                  id: doc.id,
                  name: doc.data()['name'] as String,
                  note: doc.data()['note'] as String? ?? '',
                ),
            ],
          );

  Future<void> updateNote(String id, String note) =>
      collection.doc(id).update({'note': note});

  Stream<bool> watchSaved(String id) =>
      collection.doc(id).snapshots().map((snapshot) => snapshot.exists);

  Future<void> setSaved(String id, Recipe recipe, bool save) async {
    final document = collection.doc(id);
    if (save) {
      await document.set(recipe.toMap(), SetOptions(merge: true));
    } else {
      await document.delete();
    }
  }
}
