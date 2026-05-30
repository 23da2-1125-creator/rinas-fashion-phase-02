import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/product_catalog.dart';
import '../models/product_model.dart';
import 'seed_service.dart';

class ProductService {
  ProductService._();
  static final ProductService instance = ProductService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final Set<String> _catalogProductIds = ProductCatalog.products
      .map((product) => product['id']! as String)
      .toSet();

  Stream<List<ProductModel>> streamProducts() =>
      _db.collection('products').snapshots().map((snap) {
        final products = _mapAndSortProducts(snap);
        return products.isEmpty ? _localSeedProducts() : products;
      });

  Stream<List<ProductModel>> streamFeaturedProducts() => _db
          .collection('products')
          .where('isFeatured', isEqualTo: true)
          .snapshots()
          .map((snap) {
        final products = _mapAndSortProducts(snap);
        return products.isEmpty
            ? _localSeedProducts().where((p) => p.isFeatured).toList()
            : products;
      });

  Stream<List<ProductModel>> streamProductsByCategory(String category) {
    final query = category == 'All'
        ? _db.collection('products')
        : _db.collection('products').where('categoryId', isEqualTo: category);

    return query.snapshots().map(_mapAndSortProducts);
  }

  List<ProductModel> _localSeedProducts() {
    final products = SeedService.seedProductsData
        .map((product) => ProductModel.fromMap(
              product['id']! as String,
              product,
            ))
        .toList();
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  List<ProductModel> _mapAndSortProducts(
      QuerySnapshot<Map<String, dynamic>> snap) {
    final products = snap.docs
        .where((doc) => _catalogProductIds.contains(doc.id))
        .map((d) => ProductModel.fromMap(d.id, d.data()))
        .toList();
    products.sort((a, b) => a.name.compareTo(b.name));
    return products;
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromMap(doc.id, doc.data()!);
  }
}
