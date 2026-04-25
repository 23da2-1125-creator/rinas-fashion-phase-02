import 'package:flutter/material.dart';
import '../models/onboarding_item.dart';
import '../models/product.dart';

class DemoData {
  static const logo = 'assets/images/logo/logo.png';
  static const profileImage = 'assets/images/profile/profile.jpg';
  static const authBackground = 'assets/images/ui/auth_bg.png';

  static const onboarding = [
    OnboardingItem(
      title: 'Fashion for Everyone',
      subtitle: 'Discover men, girls and kids collections with Rinas Fashion.',
      image: 'assets/images/onboarding/onboarding_1.png',
    ),
    OnboardingItem(
      title: 'Fresh Styles Daily',
      subtitle: 'Explore new arrivals, premium picks and affordable fashion.',
      image: 'assets/images/onboarding/onboarding_2.png',
    ),
    OnboardingItem(
      title: 'Easy Shopping',
      subtitle: 'Add to cart, review your order and enjoy a smooth checkout UI.',
      image: 'assets/images/onboarding/onboarding_3.png',
    ),
  ];

  static const categories = ['All', 'Men', 'Women', 'Kids', 'Accessories'];

  static const products = [
    Product(
      id: 'p1',
      name: 'Womens Summer Sunglasses',
      category: 'Accessories',
      image: 'assets/images/products/featured_sunglasses.jpg',
      price: 3290,
      oldPrice: 4200,
      rating: 4.9,
      reviews: 128,
      description: 'Trendy summer sunglasses with a soft gradient lens and premium frame for everyday fashion.',
      sizes: ['Free'],
      colors: [Color(0xFFE58B96), Color(0xFFB67C82), Color(0xFF202020)],
    ),
    Product(
      id: 'p2',
      name: 'Product Rubber Shoe',
      category: 'Men',
      image: 'assets/images/products/featured_shoe_purple.jpg',
      price: 3990,
      oldPrice: 5200,
      rating: 4.8,
      reviews: 96,
      description: 'Comfortable slip-on rubber shoes designed for casual wear and long-lasting support.',
      sizes: ['39', '40', '41', '42', '43'],
      colors: [Color(0xFF111111), Color(0xFF826A5F), Color(0xFFE7D8CB)],
    ),
    Product(
      id: 'p3',
      name: 'Laverna Wrap Midi Dress',
      category: 'Women',
      image: 'assets/images/products/laverna.jpg',
      price: 4500,
      oldPrice: 5500,
      rating: 4.9,
      reviews: 128,
      description: 'Elegant wrap midi dress with a flattering fit, perfect for every occasion. Made with premium fabric for all-day comfort and style.',
      sizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
      colors: [Color(0xFFE78998), Color(0xFFB77786), Color(0xFF191919), Color(0xFF8D9B8D), Color(0xFFE7CDB8)],
    ),
    Product(
      id: 'p4',
      name: 'Anix Gold Watch',
      category: 'Accessories',
      image: 'assets/images/products/featured_watch.jpg',
      price: 5490,
      oldPrice: 6900,
      rating: 4.7,
      reviews: 71,
      description: 'Elegant gold watch with a classic dial, suitable for office, casual and special events.',
      sizes: ['Free'],
      colors: [Color(0xFFD5AE62), Color(0xFF1C1C1C), Color(0xFFE7E1D6)],
    ),
    Product(
      id: 'p5',
      name: 'Kids Tops',
      category: 'Kids',
      image: 'assets/images/products/kids_top.jpg',
      price: 2890,
      oldPrice: 3600,
      rating: 4.9,
      reviews: 62,
      description: 'Soft and colorful kids top with comfortable stitching for daily wear.',
      sizes: ['2Y', '4Y', '6Y', '8Y'],
      colors: [Color(0xFFE78998), Color(0xFFB77786), Color(0xFF191919)],
    ),
    Product(
      id: 'p6',
      name: 'Crystal Ring',
      category: 'Accessories',
      image: 'assets/images/products/ring.jpg',
      price: 3590,
      oldPrice: 4800,
      rating: 4.9,
      reviews: 88,
      description: 'A sparkling crystal ring with a stylish finish for parties and gift moments.',
      sizes: ['6', '7', '8'],
      colors: [Color(0xFFE7CDB8), Color(0xFFB77786), Color(0xFF191919)],
    ),
    Product(
      id: 'p7',
      name: 'Romantic Perfume',
      category: 'Women',
      image: 'assets/images/products/featured_perfume.jpg',
      price: 2490,
      oldPrice: 3300,
      rating: 4.6,
      reviews: 54,
      description: 'A soft romantic fragrance for daily freshness and elegant moments.',
      sizes: ['50ml'],
      colors: [Color(0xFFF4A6B4)],
    ),
    Product(
      id: 'p8',
      name: 'Formal Men Shoes',
      category: 'Men',
      image: 'assets/images/products/formal_shoe.jpg',
      price: 5490,
      oldPrice: 7200,
      rating: 4.8,
      reviews: 110,
      description: 'Premium formal shoes with a smart shape and cushioned sole for office wear.',
      sizes: ['39', '40', '41', '42', '43'],
      colors: [Color(0xFF111111), Color(0xFF4B352B)],
    ),
  ];
}
