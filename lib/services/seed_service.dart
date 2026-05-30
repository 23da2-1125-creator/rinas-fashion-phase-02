import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/product_catalog.dart';

class SeedResult {
  final bool inserted;
  final int existingCount;
  final int insertedCount;

  const SeedResult({
    required this.inserted,
    required this.existingCount,
    required this.insertedCount,
  });
}

class SeedService {
  SeedService._();
  static final SeedService instance = SeedService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const List<Map<String, dynamic>> seedProductsData =
      ProductCatalog.products;

  static const List<String> oldSeedProductIds = [
    'p001',
    'p002',
    'p003',
    'p004',
    'p005',
    'kids_wear_002',
    'women_top_002',
  ];

  Future<SeedResult> seedProducts() async {
    final productsRef = _db.collection('products');
    final existingProducts = await productsRef.get();
    final existingIds = existingProducts.docs.map((doc) => doc.id).toSet();
    final existingCount = existingProducts.size;

    final batch = _db.batch();
    var insertedCount = 0;

    for (final oldProductId in oldSeedProductIds) {
      batch.delete(productsRef.doc(oldProductId));
    }

    for (final product in seedProductsData) {
      final productId = product['id']! as String;
      final productData = Map<String, dynamic>.from(product);

      if (!existingIds.contains(productId)) {
        insertedCount++;
        productData['createdAt'] = FieldValue.serverTimestamp();
      }
      productData['updatedAt'] = FieldValue.serverTimestamp();

      batch.set(
        productsRef.doc(productId),
        productData,
        SetOptions(merge: true),
      );
    }

    await batch.commit();

    return SeedResult(
      inserted: insertedCount > 0,
      existingCount: existingCount,
      insertedCount: insertedCount,
    );
  }
}
