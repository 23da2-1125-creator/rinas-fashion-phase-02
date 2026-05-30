import 'package:flutter/material.dart';

class HomeBannerItem {
  final String title;
  final String subtitle;
  final String buttonText;
  final String imagePath;
  final String categoryName;
  final List<Color> colors;
  final Alignment imageAlignment;

  const HomeBannerItem({
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.imagePath,
    required this.categoryName,
    required this.colors,
    this.imageAlignment = Alignment.center,
  });
}
