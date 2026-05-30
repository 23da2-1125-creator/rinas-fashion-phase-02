import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class WishlistService {
  WishlistService._();
  static final WishlistService instance = WishlistService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _wishlistRef(String userId) =>
      _db.collection('users').doc(userId).collection('wishlist');

  Stream<Set<String>> streamWishlistIds(String userId) {
    return _wishlistRef(userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => (doc.data()['productId'] as String?) ?? doc.id)
              .where((id) => id.trim().isNotEmpty)
              .toSet(),
        );
  }

  Future<void> add({
    required String userId,
    required String productId,
  }) async {
    debugPrint('Saving wishlist to users/$userId/wishlist/$productId');
    await _wishlistRef(userId).doc(productId).set({
      'userId': userId,
      'productId': productId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> remove({
    required String userId,
    required String productId,
  }) {
    return _wishlistRef(userId).doc(productId).delete();
  }
}
