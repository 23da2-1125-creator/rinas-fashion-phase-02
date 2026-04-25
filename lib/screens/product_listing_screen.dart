import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../data/demo_data.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/top_icon_button.dart';

class ProductListingScreen extends StatefulWidget {
  final String? initialCategory;
  const ProductListingScreen({super.key, this.initialCategory});
  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  late String _category = widget.initialCategory ?? 'All';
  bool _grid = true;

  @override
  Widget build(BuildContext context) {
    final products = _category == 'All' ? DemoData.products : DemoData.products.where((p) => p.category == _category).toList();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ResponsivePage(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  TopIconButton(icon: Icons.arrow_back_ios_new, onTap: () => Navigator.canPop(context) ? Navigator.pop(context) : Navigator.pushReplacementNamed(context, AppRoutes.main)),
                  const Expanded(child: Center(child: Text('Products', style: TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.w900)))),
                  IconButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.search), icon: const Icon(Icons.search, size: 26)),
                  Stack(
                    children: [
                      IconButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.cart), icon: const Icon(Icons.shopping_cart_outlined, size: 26)),
                      Positioned(right: 8, top: 7, child: CircleAvatar(radius: 8, backgroundColor: AppTheme.primary, child: Text('${context.watch<CartProvider>().count}', style: const TextStyle(fontSize: 9, color: Colors.white)))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _SmallChip(text: 'Sort', icon: Icons.keyboard_arrow_down, onTap: () {}),
                  const SizedBox(width: 10),
                  _SmallChip(text: 'Filter', icon: Icons.tune, onTap: () {}),
                  const Spacer(),
                  _ViewToggle(grid: _grid, onTap: () => setState(() => _grid = !_grid)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: DemoData.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 28),
                  itemBuilder: (_, i) {
                    final c = DemoData.categories[i];
                    final active = c == _category;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c),
                      child: Column(
                        children: [
                          Text(c, style: TextStyle(fontSize: 14, color: active ? AppTheme.primary : AppTheme.muted, fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
                          const SizedBox(height: 8),
                          AnimatedContainer(duration: const Duration(milliseconds: 180), height: 2, width: 54, color: active ? AppTheme.primary : Colors.transparent),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 90),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _grid ? 2 : 1,
                    childAspectRatio: _grid ? .68 : 1.55,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, i) => ProductCard(product: products[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  const _SmallChip({required this.text, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 7, offset: const Offset(0, 3))]),
          child: Row(children: [Text(text, style: const TextStyle(fontSize: 13)), const SizedBox(width: 8), Icon(icon, size: 18)]),
        ),
      );
}

class _ViewToggle extends StatelessWidget {
  final bool grid;
  final VoidCallback onTap;
  const _ViewToggle({required this.grid, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 7, offset: const Offset(0, 3))]),
          child: Row(children: [Icon(Icons.grid_view_rounded, color: grid ? AppTheme.primary : AppTheme.muted, size: 20), const SizedBox(width: 12), Icon(Icons.view_list_rounded, color: grid ? AppTheme.muted : AppTheme.primary, size: 20)]),
        ),
      );
}
