import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartService {
  CartService._();
  static final CartService instance = CartService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addToCart({
    required String userId,
    required ProductModel product,
    required String selectedSize,
    required String selectedColor,
    required int quantity,
  }) async {
    // ignore: avoid_print
    print('UID: $userId');
    // ignore: avoid_print
    print('Saving cart to users/$userId/cart/${product.id}');
    final itemRef =
        _db.collection('users').doc(userId).collection('cart').doc(product.id);

    final snapshot = await itemRef.get();
    final existingQuantity =
        snapshot.exists ? (snapshot.data()?['quantity'] as int? ?? 0) : 0;
    final existingCreatedAt = snapshot.data()?['createdAt'] as Timestamp?;
    final newQuantity = existingQuantity + quantity;
    final total = product.price * newQuantity;

    final item = CartItemModel(
      productId: product.id,
      name: product.name,
      price: product.price,
      oldPrice: product.oldPrice,
      imageUrl: product.imageUrl,
      category: product.category,
      selectedSize: selectedSize,
      selectedColor: selectedColor,
      quantity: newQuantity,
      total: total,
      userId: userId,
      createdAt: existingCreatedAt,
      updatedAt: Timestamp.now(),
    );

    await itemRef.set({
      ...item.toMap(),
      if (existingCreatedAt == null) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromCart({
    required String userId,
    required String productId,
  }) async {
    final itemRef =
        _db.collection('users').doc(userId).collection('cart').doc(productId);
    await itemRef.delete();
  }

  Future<void> updateQuantity({
    required String userId,
    required String productId,
    required int quantity,
  }) async {
    final itemRef =
        _db.collection('users').doc(userId).collection('cart').doc(productId);

    if (quantity <= 0) {
      await itemRef.delete();
      return;
    }

    final snapshot = await itemRef.get();
    if (!snapshot.exists) return;
    final price = (snapshot.data()?['price'] as num?)?.toDouble() ?? 0.0;
    await itemRef.update({
      'quantity': quantity,
      'total': price * quantity,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<CartItemModel>> streamCartItems(String userId) {
    // ignore: avoid_print
    print('Loading cart from users/$userId/cart');
    return _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => CartItemModel.fromMap(doc.data())).toList());
  }

  Future<List<CartItemModel>> fetchCartItems(String userId) async {
    // ignore: avoid_print
    print('Loading cart from users/$userId/cart');
    final snapshot =
        await _db.collection('users').doc(userId).collection('cart').get();
    return snapshot.docs
        .map((doc) => CartItemModel.fromMap({
              ...doc.data(),
              'productId': doc.data()['productId'] as String? ?? doc.id,
            }))
        .toList();
  }

  Future<void> clearCart(String userId) async {
    final collectionRef =
        _db.collection('users').doc(userId).collection('cart');
    final snapshot = await collectionRef.get();
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
