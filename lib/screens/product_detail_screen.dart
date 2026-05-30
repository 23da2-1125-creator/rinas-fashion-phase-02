import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../services/cart_service.dart';
import '../widgets/product_image.dart';
import '../widgets/top_icon_button.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedSize;
  int _selectedColor = 0;
  int _quantity = 1;
  int _selectedImage = 0;
  bool _busy = false;

  ProductModel get product => widget.product;

  List<String> get _images => [product.imageUrl];

  Future<bool> _addToCart({bool showMessage = true}) async {
    if (_selectedSize == null || _selectedSize!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a size')),
      );
      return false;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to add items to cart')),
      );
      Navigator.pushNamed(context, AppRoutes.login);
      return false;
    }

    setState(() => _busy = true);
    try {
      await CartService.instance.addToCart(
        userId: user.uid,
        product: product,
        selectedSize: _selectedSize!,
        selectedColor: _selectedColorValue,
        quantity: _quantity,
      );

      if (!mounted) return false;
      context.read<CartProvider>().add(
            product.toLegacyProduct(),
            quantity: _quantity,
            size: _selectedSize!,
            colorIndex: _selectedColor,
          );

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to cart successfully')),
        );
      }
      return true;
    } on FirebaseException catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase error (${e.code}): ${e.message ?? e}'),
        ),
      );
      return false;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to add to cart: $e')),
      );
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _buyNow() async {
    final added = await _addToCart(showMessage: false);
    if (!mounted || !added) return;
    Navigator.pushNamed(context, AppRoutes.checkout);
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final favorite = wishlist.contains(product.id);
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      bottomNavigationBar: _BottomActionBar(
        busy: _busy,
        onAddToCart: _addToCart,
        onBuyNow: _buyNow,
      ),
      body: SafeArea(
        child: ResponsivePage(
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 820;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                child: Column(
                  children: [
                    _TopBar(
                      favorite: favorite,
                      onBack: () => Navigator.pop(context),
                      onFavorite: () => _toggleWishlist(wishlist, user),
                      onCart: () =>
                          Navigator.pushNamed(context, AppRoutes.cart),
                    ),
                    const SizedBox(height: 14),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _imageSection()),
                          const SizedBox(width: 22),
                          Expanded(child: _detailsSection()),
                        ],
                      )
                    else ...[
                      _imageSection(),
                      const SizedBox(height: 16),
                      _detailsSection(),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _imageSection() {
    return _InfoCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Hero(
            tag: 'product-${product.id}',
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3F5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: AspectRatio(
                aspectRatio: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ProductImage(
                      imageUrl: _images[_selectedImage],
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_images.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                primary: false,
                itemCount: _images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, index) {
                  final active = index == _selectedImage;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedImage = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 64,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3F5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: active ? AppTheme.primary : AppTheme.border,
                          width: active ? 1.5 : 1,
                        ),
                      ),
                      child: ProductImage(
                        imageUrl: _images[index],
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.ios_share, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Pill(text: product.categoryName),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 17),
                      const SizedBox(width: 4),
                      Text(
                        '${product.displayRating.toStringAsFixed(1)} (${product.displayReviews} reviews)',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Rs ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (product.oldPrice != null &&
                      product.oldPrice! > product.price) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        'Rs ${product.oldPrice!.toStringAsFixed(2)}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                product.description.isNotEmpty
                    ? product.description
                    : 'Premium fashion piece designed for comfort, quality, and confident everyday styling.',
                style: const TextStyle(
                  color: AppTheme.muted,
                  height: 1.45,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                product.stock > 0
                    ? '${product.stock} items available'
                    : 'Out of stock',
                style: TextStyle(
                  color: product.stock > 0 ? AppTheme.success : Colors.red,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _InfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('Available Sizes'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: product.sizes.map((size) {
                  final active = _selectedSize == size;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSize = size),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 54,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppTheme.primaryLight : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active ? AppTheme.primary : AppTheme.border,
                          width: active ? 1.4 : 1,
                        ),
                      ),
                      child: Text(
                        size,
                        style: TextStyle(
                          color: active ? AppTheme.primary : AppTheme.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const _SectionLabel('Color Options'),
              const SizedBox(height: 10),
              Row(
                children: List.generate(product.colors.length, (index) {
                  final active = _selectedColor == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active ? AppTheme.primary : Colors.transparent,
                          width: 1.4,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: product.colors[index],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const _SectionLabel('Quantity'),
                  const Spacer(),
                  _QuantityStepper(
                    value: _quantity,
                    onMinus: () => setState(
                      () => _quantity = _quantity > 1 ? _quantity - 1 : 1,
                    ),
                    onPlus: () => setState(() => _quantity++),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _InfoCard(
          child: Row(
            children: [
              Expanded(
                child: _Feature(
                  icon: Icons.eco_outlined,
                  text: 'Premium\nFabric',
                ),
              ),
              Expanded(
                child: _Feature(
                  icon: Icons.straighten_outlined,
                  text: 'Perfect\nFit',
                ),
              ),
              Expanded(
                child: _Feature(
                  icon: Icons.verified_user_outlined,
                  text: 'Quality\nAssured',
                ),
              ),
              Expanded(
                child: _Feature(
                  icon: Icons.inventory_2_outlined,
                  text: 'Easy\nReturns',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String get _selectedColorValue {
    if (product.colorHex != null && _selectedColor < product.colorHex!.length) {
      return product.colorHex![_selectedColor];
    }

    final colors = product.colors;
    if (_selectedColor >= colors.length) return '';
    final colorValue = colors[_selectedColor].toARGB32().toRadixString(16);
    return '#${colorValue.padLeft(8, '0').substring(2).toUpperCase()}';
  }

  Future<void> _toggleWishlist(WishlistProvider wishlist, User? user) async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to save wishlist items')),
      );
      Navigator.pushNamed(context, AppRoutes.login);
      return;
    }

    try {
      await wishlist.toggle(product.id, userId: user.uid);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update wishlist: $e')),
      );
    }
  }
}

class _TopBar extends StatelessWidget {
  final bool favorite;
  final VoidCallback onBack;
  final VoidCallback onFavorite;
  final VoidCallback onCart;

  const _TopBar({
    required this.favorite,
    required this.onBack,
    required this.onFavorite,
    required this.onCart,
  });

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().count;

    return Row(
      children: [
        TopIconButton(icon: Icons.arrow_back_ios_new, onTap: onBack),
        const Expanded(
          child: Center(
            child: Text(
              'Product Details',
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 23,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        TopIconButton(
          icon: favorite ? Icons.favorite : Icons.favorite_border,
          onTap: onFavorite,
        ),
        const SizedBox(width: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            TopIconButton(icon: Icons.shopping_bag_outlined, onTap: onCart),
            if (cartCount > 0)
              Positioned(
                right: -2,
                top: -2,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: AppTheme.primary,
                  child: Text(
                    '$cartCount',
                    style: const TextStyle(color: Colors.white, fontSize: 8),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  final bool busy;
  final Future<bool> Function({bool showMessage}) onAddToCart;
  final VoidCallback onBuyNow;

  const _BottomActionBar({
    required this.busy,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 16,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : () => onAddToCart(),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to Cart'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : onBuyNow,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Buy Now',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _InfoCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .045),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;

  const _Pill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QuantityStepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove, size: 17),
            color: AppTheme.primary,
            constraints: const BoxConstraints.tightFor(width: 38, height: 38),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(Icons.add, size: 17),
            color: AppTheme.primary,
            constraints: const BoxConstraints.tightFor(width: 38, height: 38),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Feature({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 21,
          backgroundColor: AppTheme.primaryLight,
          child: Icon(icon, color: AppTheme.primary, size: 21),
        ),
        const SizedBox(height: 7),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
