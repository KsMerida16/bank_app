import 'package:bank_app/core/constants/app_firebase_tables.dart';
import 'package:bank_app/core/errors/error_mapper.dart';
import 'package:bank_app/features/dashboard/data/models/movement_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseMovementsDataSource {
  FirebaseMovementsDataSource({required FirebaseFirestore firestore})
    : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Future<List<MovementModel>> getMovements(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppFirebaseCollections.movements)
          .where(AppFirebaseKeys.movementsKey, isEqualTo: userId)
          .get();
      return querySnapshot.docs
          .map((doc) => MovementModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw mapToFailure(e, context: 'cargar movimientos');
    }
  }

  /// Si [productId] viene (número de cuenta o de tarjeta), solo trae los
  /// movimientos de ese producto; si no, todos los del usuario.
  Future<List<MovementModel>> getMovementsByPage(
    String userId,
    int limit,
    String timestamp, {
    String? productId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection(AppFirebaseCollections.movements)
          .where(AppFirebaseKeys.movementsKey, isEqualTo: userId);
      if (productId != null) {
        query = query.where(
          AppFirebaseKeys.movementsProductKey,
          isEqualTo: productId,
        );
      }
      final baseQuery = query
          .orderBy('timestamp', descending: true)
          .limit(limit);

      final querySnapshot = await (timestamp.isEmpty
          ? baseQuery.get()
          : baseQuery.startAfter([timestamp]).get());

      return querySnapshot.docs
          .map((doc) => MovementModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw mapToFailure(e, context: 'cargar movimientos');
    }
  }
}
