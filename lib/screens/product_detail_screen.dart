import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/quantity_selector.dart';
import '../widgets/top_icon_button.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _color = 0;
  int _qty = 1;
  late String _size = widget.product.sizes.first;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final wishlist = context.watch<WishlistProvider>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: ResponsivePage(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Stack(
                      children: [
                        SizedBox(
                          height: 360,
                          width: double.infinity,
                          child: Hero(tag: 'product-${product.id}', child: Image.asset(product.image, fit: BoxFit.cover)),
                        ),
                        Positioned(top: MediaQuery.paddingOf(context).top + 16, left: 16, child: TopIconButton(icon: Icons.arrow_back_ios_new, onTap: () => Navigator.pop(context))),
                        Positioned(
                          top: MediaQuery.paddingOf(context).top + 16,
                          right: 70,
                          child: TopIconButton(icon: wishlist.contains(product.id) ? Icons.favorite : Icons.favorite_border, onTap: () => wishlist.toggle(product.id)),
                        ),
                        Positioned(
                          top: MediaQuery.paddingOf(context).top + 16,
                          right: 16,
                          child: Stack(
                            children: [
                              TopIconButton(icon: Icons.shopping_bag_outlined, onTap: () => Navigator.pushNamed(context, AppRoutes.cart)),
                              const Positioned(right: 2, top: 1, child: CircleAvatar(radius: 8, backgroundColor: AppTheme.primary, child: Text('2', style: TextStyle(color: Colors.white, fontSize: 9)))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [Expanded(child: Text(_shortName(product.name), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))), IconButton(onPressed: () {}, icon: const Icon(Icons.ios_share, size: 24))]),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 15),
                              Text(' ${product.rating}  (${product.reviews} reviews)', style: const TextStyle(color: AppTheme.primary, fontSize: 12)),
                              const SizedBox(width: 18),
                              Container(width: 1, height: 14, color: AppTheme.border),
                              const SizedBox(width: 18),
                              const Text('Sold 1.2k+', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Text('Rs : ${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                              const SizedBox(width: 14),
                              Text('Rs : ${product.oldPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppTheme.muted, decoration: TextDecoration.lineThrough, fontSize: 13)),
                              const SizedBox(width: 10),
                              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(4)), child: const Text('28% OFF', style: TextStyle(color: AppTheme.primary, fontSize: 9, fontWeight: FontWeight.w800))),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(product.description, style: const TextStyle(color: AppTheme.muted, height: 1.45, fontSize: 13)),
                          const SizedBox(height: 16),
                          const Text('Color: Dusty Pink', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          Row(children: List.generate(product.colors.length, (i) => GestureDetector(onTap: () => setState(() => _color = i), child: Container(margin: const EdgeInsets.only(right: 14), padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _color == i ? AppTheme.primary : Colors.transparent)), child: CircleAvatar(radius: 15, backgroundColor: product.colors[i]))))),
                          const SizedBox(height: 18),
                          Row(children: const [Text('Size: M', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), Spacer(), Text('Size Guide  ▭', style: TextStyle(fontSize: 12, color: AppTheme.primary))]),
                          const SizedBox(height: 10),
                          Row(
                            children: product.sizes.map((size) {
                              final selected = _size == size;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _size = size),
                                  child: Container(
                                    height: 38,
                                    margin: const EdgeInsets.only(right: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: selected ? AppTheme.primary : AppTheme.border)),
                                    child: Text(size, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? AppTheme.primary : AppTheme.text)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Row(children: [const Text('Quantity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)), const Spacer(), Row(children: const [CircleAvatar(radius: 5, backgroundColor: AppTheme.success), SizedBox(width: 6), Text('In Stock', style: TextStyle(color: AppTheme.success, fontSize: 12, fontWeight: FontWeight.w700))])]),
                          const SizedBox(height: 10),
                          QuantitySelector(value: _qty, onMinus: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1), onPlus: () => setState(() => _qty++)),
                          const SizedBox(height: 22),
                          const Row(children: [
                            Expanded(child: _Feature(icon: Icons.eco_outlined, text: 'Premium\nFabric')),
                            Expanded(child: _Feature(icon: Icons.straighten_outlined, text: 'Perfect\nFit')),
                            Expanded(child: _Feature(icon: Icons.verified_user_outlined, text: 'Quality\nAssured')),
                            Expanded(child: _Feature(icon: Icons.inventory_2_outlined, text: 'Easy\nReturns')),
                          ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                decoration: const BoxDecoration(color: Colors.white),
                child: Row(
                  children: [
                    Expanded(child: OutlinedButton.icon(onPressed: () { context.read<CartProvider>().add(product, quantity: _qty, size: _size); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to cart'))); }, icon: const Icon(Icons.shopping_bag_outlined), label: const Text('Add to Cart'), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primary, side: const BorderSide(color: AppTheme.primary), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))))),
                    const SizedBox(width: 14),
                    Expanded(child: AppButton(text: 'Buy Now', onPressed: () { context.read<CartProvider>().add(product, quantity: _qty, size: _size); Navigator.pushNamed(context, AppRoutes.cart); })),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortName(String name) => name.contains('Laverna') ? 'Lavema' : name;
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Feature({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(border: Border(right: BorderSide(color: AppTheme.border))),
        child: Column(children: [Icon(icon, color: AppTheme.primary, size: 24), const SizedBox(height: 5), Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))]),
      );
}
