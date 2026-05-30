import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'product.dart' as legacy;

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String categoryId;
  final String categoryName;
  final String imageUrl;
  final List<String> sizes;
  final bool isFeatured;
  final bool isNewArrival;
  final int stock;
  final Timestamp createdAt;
  final double? oldPrice;
  final double? rating;
  final int? reviews;
  final List<String>? colorHex;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    String? categoryId,
    String? categoryName,
    required this.imageUrl,
    required this.sizes,
    required this.isFeatured,
    this.isNewArrival = false,
    required this.stock,
    required this.createdAt,
    this.oldPrice,
    this.rating,
    this.reviews,
    this.colorHex,
  })  : categoryName = categoryName ?? category,
        categoryId = categoryId ?? _toCategoryId(categoryName ?? category);

  static String _toCategoryId(String value) => value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');

  List<Color> get colors {
    if (colorHex == null || colorHex!.isEmpty) {
      return [Colors.black, Colors.grey, Colors.white];
    }
    return colorHex!.map((hex) {
      final sanitized = hex.replaceAll('#', '');
      try {
        return Color(int.parse('0xFF$sanitized'));
      } catch (_) {
        return Colors.black;
      }
    }).toList();
  }

  double get displayOldPrice => oldPrice ?? price;

  double get displayRating => rating ?? 4.5;

  int get displayReviews => reviews ?? 10;

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    final categoryName = (map['categoryName'] as String?) ??
        (map['category'] as String?) ??
        'All';
    final rawColors = map['colors'] ?? map['colorHex'];

    return ProductModel(
      id: id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] as num?)?.toDouble() ?? 0.0,
      category: categoryName,
      categoryId: map['categoryId'] as String? ?? _toCategoryId(categoryName),
      categoryName: categoryName,
      imageUrl: map['imageUrl'] as String? ?? '',
      sizes: List<String>.from(map['sizes'] ?? const ['Free']),
      isFeatured: map['isFeatured'] as bool? ?? false,
      isNewArrival: map['isNewArrival'] as bool? ?? false,
      stock: map['stock'] as int? ?? 0,
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
      oldPrice: (map['oldPrice'] as num?)?.toDouble(),
      rating: (map['rating'] as num?)?.toDouble(),
      reviews: map['reviews'] as int?,
      colorHex: rawColors != null ? List<String>.from(rawColors) : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'imageUrl': imageUrl,
        'sizes': sizes,
        'isFeatured': isFeatured,
        'isNewArrival': isNewArrival,
        'stock': stock,
        'createdAt': createdAt,
        'oldPrice': oldPrice,
        'rating': rating,
        'reviews': reviews,
        'colors': colorHex,
        'colorHex': colorHex,
      };

  // Convert to the legacy UI Product model for reuse
  legacy.Product toLegacyProduct() {
    final colorList = colors;
    return legacy.Product(
      id: id,
      name: name,
      category: category,
      image: imageUrl,
      price: price,
      oldPrice: displayOldPrice,
      rating: displayRating,
      reviews: displayReviews,
      description: description,
      sizes: sizes,
      colors: colorList,
    );
  }

  factory ProductModel.fromLegacyProduct(legacy.Product product) =>
      ProductModel(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        category: product.category,
        categoryId: _toCategoryId(product.category),
        categoryName: product.category,
        imageUrl: product.image,
        sizes: product.sizes,
        isFeatured: false,
        isNewArrival: false,
        stock: 10,
        createdAt: Timestamp.now(),
        oldPrice: product.oldPrice,
        rating: product.rating,
        reviews: product.reviews,
        colorHex: product.colors
            .map((c) =>
                '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}')
            .toList(),
      );
}
