import 'package:flutter/material.dart';

import '../models/home_banner_model.dart';

class HomeBannerData {
  static const List<HomeBannerItem> items = [
    HomeBannerItem(
      title: 'Rinas Fashion\nNew Collection',
      subtitle: 'Elegant Styles',
      buttonText: 'Shop Now',
      imagePath: 'assets/banners/rinas_new_collection.png',
      categoryName: 'All',
      colors: [Color(0xFFFFF4F0), Color(0xFFFFDCE6), Color(0xFFFFF8FB)],
      imageAlignment: Alignment.centerRight,
    ),
    HomeBannerItem(
      title: 'Women Dress Collection',
      subtitle: 'Soft & Stylish',
      buttonText: 'Explore Dresses',
      imagePath: 'assets/banners/rinas_women_dress.png',
      categoryName: 'Women',
      colors: [Color(0xFFFFEEF2), Color(0xFFFFD6DF), Color(0xFFFFFBFA)],
      imageAlignment: Alignment.centerRight,
    ),
    HomeBannerItem(
      title: "Men's Style",
      subtitle: 'Smart Casual Looks',
      buttonText: "View Men's",
      imagePath: 'assets/banners/rinas_mens_style.png',
      categoryName: 'Men',
      colors: [Color(0xFFFFF7EA), Color(0xFFFFDFD4), Color(0xFFFFFBF6)],
      imageAlignment: Alignment.centerRight,
    ),
    HomeBannerItem(
      title: 'Fashion Accessories',
      subtitle: 'Bags • Beauty • Style',
      buttonText: 'Discover',
      imagePath: 'assets/banners/rinas_accessories.png',
      categoryName: 'Accessories',
      colors: [Color(0xFFFFF8FB), Color(0xFFEFD7DF), Color(0xFFFFFFFF)],
      imageAlignment: Alignment.centerRight,
    ),
    HomeBannerItem(
      title: 'Special Offer',
      subtitle: 'Up to 50% Off',
      buttonText: 'Grab Offer',
      imagePath: 'assets/banners/rinas_special_offer.png',
      categoryName: 'All',
      colors: [Color(0xFFFFF2F4), Color(0xFFFFE6D7), Color(0xFFFFFBFA)],
      imageAlignment: Alignment.centerRight,
    ),
  ];

  static const Map<String, String> imagePrompts = {
    'rinas_new_collection.png':
        'Luxury fashion e-commerce hero banner for Rinas Fashion New Collection. Realistic South Asian female fashion model in elegant blush pink outfit, boutique interior, floral accents, left-side negative space, no text, no watermark.',
    'rinas_women_dress.png':
        'Luxury fashion e-commerce hero banner for Women Dress Collection. Realistic South Asian female model in a refined dress, blush beige editorial studio, left-side negative space, no text, no watermark.',
    'rinas_mens_style.png':
        "Luxury fashion e-commerce hero banner for Men's Style. Realistic South Asian male model in premium smart casual shirt, urban boutique lounge, left-side negative space, no text, no watermark.",
    'rinas_accessories.png':
        'Luxury fashion accessories hero banner. Handbag, watch, cosmetics, perfume, sunglasses, jewelry in blush beige rose-gold setting, left-side negative space, no text, no watermark.',
    'rinas_special_offer.png':
        'Luxury fashion sale hero banner. Realistic South Asian female model holding shopping bags in premium boutique, subtle festive glow, left-side negative space, no text, no watermark.',
  };
}
