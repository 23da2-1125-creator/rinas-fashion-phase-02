import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class ProductImage extends StatelessWidget {
  static const fallbackAsset = 'assets/images/products/laverna.jpg';

  final String imageUrl;
  final BoxFit fit;
  final Alignment alignment;

  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedImageUrl = _normalizeImagePath(imageUrl);

    if (normalizedImageUrl.isEmpty) {
      return _fallback();
    }

    if (normalizedImageUrl.startsWith('http')) {
      return Image.network(
        normalizedImageUrl,
        fit: fit,
        alignment: alignment,
        filterQuality: FilterQuality.high,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    return Image.asset(
      normalizedImageUrl,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  String _normalizeImagePath(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('assets/assets/')) {
      return trimmed.replaceFirst('assets/assets/', 'assets/');
    }
    return trimmed;
  }

  Widget _fallback() {
    return Image.asset(
      fallbackAsset,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.broken_image, color: AppTheme.primary),
      ),
    );
  }
}
