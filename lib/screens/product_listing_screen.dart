import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';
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
  late String _category = _normalizeCategory(widget.initialCategory);
  bool _grid = true;
  final ScrollController _pageScrollController = ScrollController();
  late final Stream<List<ProductModel>> _productsStream =
      ProductService.instance.streamProducts();

  static String _normalizeCategory(String? value) {
    final category = value?.trim();
    if (category == null || category.isEmpty) return 'All';

    switch (category.toLowerCase()) {
      case 'all':
        return 'All';
      case 'women dress':
      case 'women_dress':
        return 'women_dress';
      case 'women top':
      case 'women_top':
        return 'women_top';
      case 'men shirt':
      case 'men_shirt':
        return 'men_shirt';
      case 'men t-shirt':
      case 'men tshirt':
      case 'men_tshirt':
        return 'men_tshirt';
      case 'kids wear':
      case 'kids_wear':
        return 'kids_wear';
      case 'shoes':
        return 'shoes';
      case 'bags':
        return 'bags';
      case 'watches':
        return 'watches';
      case 'accessories':
        return 'accessories';
      case 'cosmetics':
        return 'cosmetics';
      default:
        return category;
    }
  }

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showPageScrollbar = constraints.maxWidth >= 600;

            return ScrollbarTheme(
              data: ScrollbarTheme.of(context).copyWith(
                thickness: WidgetStateProperty.all(6),
                radius: const Radius.circular(20),
                thumbColor: WidgetStateProperty.all(
                  const Color(0xFFE65471),
                ),
                trackColor: WidgetStateProperty.all(
                  const Color(0xFFFFE4EA),
                ),
                trackBorderColor: WidgetStateProperty.all(Colors.transparent),
              ),
              child: Scrollbar(
                controller: _pageScrollController,
                thumbVisibility: showPageScrollbar,
                trackVisibility: showPageScrollbar,
                interactive: true,
                scrollbarOrientation: ScrollbarOrientation.right,
                child: SingleChildScrollView(
                  controller: _pageScrollController,
                  primary: false,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  child: ResponsivePage(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            TopIconButton(
                              icon: Icons.arrow_back_ios_new,
                              onTap: () => Navigator.canPop(context)
                                  ? Navigator.pop(context)
                                  : Navigator.pushReplacementNamed(
                                      context,
                                      AppRoutes.main,
                                    ),
                            ),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Products',
                                  style: TextStyle(
                                    fontFamily: 'serif',
                                    fontSize: 25,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pushNamed(
                                  context, AppRoutes.search),
                              icon: const Icon(Icons.search, size: 26),
                            ),
                            Stack(
                              children: [
                                IconButton(
                                  onPressed: () => Navigator.pushNamed(
                                      context, AppRoutes.cart),
                                  icon: const Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 26,
                                  ),
                                ),
                                Positioned(
                                  right: 8,
                                  top: 7,
                                  child: CircleAvatar(
                                    radius: 8,
                                    backgroundColor: AppTheme.primary,
                                    child: Text(
                                      '${context.watch<CartProvider>().count}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _SmallChip(
                              text: 'Sort',
                              icon: Icons.keyboard_arrow_down,
                              onTap: () {},
                            ),
                            const SizedBox(width: 10),
                            _SmallChip(
                              text: 'Filter',
                              icon: Icons.tune,
                              onTap: () {},
                            ),
                            const Spacer(),
                            _ViewToggle(
                              grid: _grid,
                              onTap: () => setState(() => _grid = !_grid),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        StreamBuilder<List<ProductModel>>(
                          stream: _productsStream,
                          builder: (context, snap) {
                            if (snap.connectionState ==
                                ConnectionState.waiting) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 80),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            if (snap.hasError) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 80),
                                child: Center(
                                  child: Text(
                                    'Unable to load products. Please check Firestore products collection.',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }
                            final products = snap.data ?? [];
                            final categoryMap = <String, String>{};
                            for (final product in products) {
                              categoryMap[product.categoryId] =
                                  product.categoryName;
                            }
                            final categories = [
                              const _ProductCategoryFilter(
                                id: 'All',
                                name: 'All',
                              ),
                              ...categoryMap.entries.map(
                                (entry) => _ProductCategoryFilter(
                                  id: entry.key,
                                  name: entry.value,
                                ),
                              ),
                            ];

                            final selectedCategory =
                                _normalizeCategory(_category);
                            final filtered = selectedCategory == 'All'
                                ? products
                                : products.where((p) {
                                    final productCategoryId =
                                        p.categoryId.toLowerCase();
                                    final productCategoryName =
                                        p.categoryName.toLowerCase();
                                    final selected =
                                        selectedCategory.toLowerCase();

                                    return productCategoryId == selected ||
                                        productCategoryName == selected;
                                  }).toList();

                            return Column(
                              children: [
                                SizedBox(
                                  height: 42,
                                  child: ListView.separated(
                                    primary: false,
                                    scrollDirection: Axis.horizontal,
                                    itemCount: categories.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(width: 28),
                                    itemBuilder: (_, i) {
                                      final c = categories[i];
                                      final active = c.id == selectedCategory;
                                      return GestureDetector(
                                        onTap: () =>
                                            setState(() => _category = c.id),
                                        child: Column(
                                          children: [
                                            Text(
                                              c.name,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: active
                                                    ? AppTheme.primary
                                                    : AppTheme.muted,
                                                fontWeight: active
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 180,
                                              ),
                                              height: 2,
                                              width: 54,
                                              color: active
                                                  ? AppTheme.primary
                                                  : Colors.transparent,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (filtered.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 80),
                                    child: Center(
                                      child: Text(
                                        'No products found. Please seed products first.',
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  )
                                else
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final gridConfig = _gridConfig(
                                        constraints.maxWidth,
                                      );

                                      return GridView.builder(
                                        shrinkWrap: true,
                                        primary: false,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: const EdgeInsets.fromLTRB(
                                          0,
                                          0,
                                          0,
                                          90,
                                        ),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: gridConfig.count,
                                          childAspectRatio: gridConfig.ratio,
                                          crossAxisSpacing: 18,
                                          mainAxisSpacing: 18,
                                        ),
                                        itemCount: filtered.length,
                                        itemBuilder: (_, i) => ProductCard(
                                          product: filtered[i],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  _GridConfig _gridConfig(double width) {
    if (!_grid) return const _GridConfig(count: 1, ratio: 1.55);
    if (width >= 1200) return const _GridConfig(count: 4, ratio: .75);
    if (width >= 800) return const _GridConfig(count: 3, ratio: .70);
    return const _GridConfig(count: 2, ratio: .68);
  }
}

class _GridConfig {
  final int count;
  final double ratio;

  const _GridConfig({required this.count, required this.ratio});
}

class _ProductCategoryFilter {
  final String id;
  final String name;

  const _ProductCategoryFilter({required this.id, required this.name});
}

class _SmallChip extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  const _SmallChip({
    required this.text,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(text, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 8),
              Icon(icon, size: 18),
            ],
          ),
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
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.grid_view_rounded,
                color: grid ? AppTheme.primary : AppTheme.muted,
                size: 20,
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.view_list_rounded,
                color: grid ? AppTheme.muted : AppTheme.primary,
                size: 20,
              ),
            ],
          ),
        ),
      );
}
