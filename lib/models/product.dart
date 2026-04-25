import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final String image;
  final double price;
  final double oldPrice;
  final double rating;
  final int reviews;
  final String description;
  final List<String> sizes;
  final List<Color> colors;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.reviews,
    required this.description,
    required this.sizes,
    required this.colors,
  });
}
