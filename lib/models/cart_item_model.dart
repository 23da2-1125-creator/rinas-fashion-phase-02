import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartItemModel {
  final String productId;
  final String name;
  final double price;
  final double? oldPrice;
  final String imageUrl;
  final String category;
  final String selectedSize;
  final String selectedColor;
  final int quantity;
  final double total;
  final String userId;
  final Timestamp? createdAt;
  final Timestamp updatedAt;

  CartItemModel({
    required this.productId,
    required this.name,
    required this.price,
    this.oldPrice,
    required this.imageUrl,
    required this.category,
    required this.selectedSize,
    this.selectedColor = '',
    required this.quantity,
    required this.total,
    this.userId = '',
    this.createdAt,
    required this.updatedAt,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map) => CartItemModel(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        oldPrice: (map['oldPrice'] as num?)?.toDouble(),
        imageUrl:
            (map['imageUrl'] as String?) ?? (map['image'] as String?) ?? '',
        category: map['category'] as String? ?? '',
        selectedSize: map['selectedSize'] as String? ?? 'M',
        selectedColor: map['selectedColor'] as String? ?? '',
        quantity: map['quantity'] as int? ?? 1,
        total: (map['total'] as num?)?.toDouble() ?? 0.0,
        userId: map['userId'] as String? ?? '',
        createdAt: map['createdAt'] as Timestamp?,
        updatedAt: map['updatedAt'] as Timestamp? ?? Timestamp.now(),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'price': price,
        'oldPrice': oldPrice,
        'image': imageUrl,
        'imageUrl': imageUrl,
        'category': category,
        'selectedSize': selectedSize,
        'selectedColor': selectedColor,
        'quantity': quantity,
        'total': total,
        'userId': userId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  CartItem toLegacyCartItem() => CartItem(
        product: Product(
          id: productId,
          name: name,
          category: category,
          image: imageUrl,
          price: price,
          oldPrice: oldPrice ?? price,
          rating: 0,
          reviews: 0,
          description: '',
          sizes: [selectedSize],
          colors: [Colors.black],
        ),
        size: selectedSize,
        quantity: quantity,
      );
}
