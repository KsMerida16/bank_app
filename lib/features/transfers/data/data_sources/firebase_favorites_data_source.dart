import 'package:bank_app/core/constants/app_firebase_tables.dart';
import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Favoritas del cliente: `users/{uid}/favorites/{número de cuenta}`.
///
/// Son preferencias del usuario (no datos bancarios), por eso las reglas de
/// Firestore permiten que su dueño las escriba. El id del documento es el
/// número de cuenta, así no se pueden duplicar.
class FirebaseFavoritesDataSource {
  FirebaseFavoritesDataSource({required FirebaseFirestore firestore})
    : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favorites(String userId) =>
      _firestore
          .collection(AppFirebaseCollections.users)
          .doc(userId)
          .collection(AppFirebaseCollections.favorites);

  Future<List<Map<String, dynamic>>> getFavorites(String userId) async {
    try {
      final snapshot = await _favorites(userId).orderBy('alias').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw mapToFailure(e, context: 'cargar favoritas');
    }
  }

  Future<void> saveFavorite(
    String userId, {
    required String alias,
    required String accountNumber,
  }) async {
    try {
      await _favorites(userId).doc(accountNumber).set({
        'alias': alias,
        'account_number': accountNumber,
      });
    } catch (e) {
      throw mapToFailure(e, context: 'guardar favorita');
    }
  }

  Future<void> removeFavorite(String userId, String accountNumber) async {
    try {
      await _favorites(userId).doc(accountNumber).delete();
    } catch (e) {
      throw mapToFailure(e, context: 'eliminar favorita');
    }
  }
}
