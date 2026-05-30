import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../models/product_model.dart';
import '../providers/wishlist_provider.dart';
import '../services/product_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wish = context.watch<WishlistProvider>();

    if (wish.ids.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Wishlist')),
        body: EmptyState(
          title: 'No favorite items',
          subtitle: 'Tap the heart icon on products to save them here.',
          icon: Icons.favorite_border,
          onAction: () => Navigator.pushNamed(context, AppRoutes.products),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: StreamBuilder<List<ProductModel>>(
        stream: ProductService.instance.streamProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = (snapshot.data ?? [])
              .where((product) => wish.ids.contains(product.id))
              .toList();

          if (products.isEmpty) {
            return EmptyState(
              title: 'No favorite items',
              subtitle: 'Saved products will appear here.',
              icon: Icons.favorite_border,
              onAction: () => Navigator.pushNamed(context, AppRoutes.products),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(18),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .68,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(product: products[i]),
          );
        },
      ),
    );
  }
}
