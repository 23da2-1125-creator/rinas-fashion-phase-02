import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import '../widgets/empty_state.dart';

class CartScreen extends StatefulWidget {
  final bool showAppBar;

  const CartScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _couponController = TextEditingController();
  Set<String> _selectedProductIds = <String>{};
  bool _save10Applied = false;
  bool _selectionInitialized = false;

  static const double _freeShippingTarget = 8000;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppTheme.bg,
        body: SafeArea(
          child: _CartContentFrame(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: EmptyState(
              title: 'Please login to view your cart',
              subtitle: 'Sign in to save and load your cart items.',
              icon: Icons.shopping_cart_outlined,
              onAction: () => Navigator.pushNamed(context, AppRoutes.login),
            ),
          ),
        ),
      );
    }

    return StreamBuilder<List<CartItemModel>>(
      stream: CartService.instance.streamCartItems(user.uid),
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final items = snapshot.data ?? [];
        _syncSelection(items);

        final selectedItems = items
            .where((item) => _selectedProductIds.contains(item.productId))
            .toList();
        final subtotal =
            selectedItems.fold<double>(0.0, (sum, item) => sum + item.total);
        final shipping =
            selectedItems.isEmpty || subtotal > 15000 ? 0.0 : 350.0;
        final baseDiscount = subtotal > 10000 ? 150.0 : 0.0;
        final couponDiscount = _save10Applied ? subtotal * .10 : 0.0;
        final total = subtotal + shipping - baseDiscount - couponDiscount;
        final itemCount =
            items.fold<int>(0, (sum, item) => sum + item.quantity);
        final selectedCount = selectedItems.length;
        final allSelected =
            items.isNotEmpty && selectedItems.length == items.length;

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: SafeArea(
            child: _CartContentFrame(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CartHeader(
                                showBackButton: widget.showAppBar,
                                itemCount: 0,
                                onClear: null,
                              ),
                              const SizedBox(height: 28),
                              _EmptyCartState(
                                onContinueShopping: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.products,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CartHeader(
                                showBackButton: widget.showAppBar,
                                itemCount: itemCount,
                                onClear: () => _confirmClearCart(user.uid),
                              ),
                              const SizedBox(height: 16),
                              _FreeShippingCard(
                                subtotal: subtotal,
                                shipping: shipping,
                                target: _freeShippingTarget,
                              ),
                              const SizedBox(height: 12),
                              _SelectAllRow(
                                isSelected: allSelected,
                                selectedCount: selectedCount,
                                totalCount: items.length,
                                onTap: () => _toggleSelectAll(
                                  items: items,
                                  selectAll: !allSelected,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ...items.map(
                                (item) => _CartItemCard(
                                  item: item,
                                  userId: user.uid,
                                  isSelected: _selectedProductIds
                                      .contains(item.productId),
                                  onSelectionChanged: () =>
                                      _toggleProductSelection(item.productId),
                                  onRemove: () => _confirmRemoveItem(
                                    userId: user.uid,
                                    item: item,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              _CouponCard(
                                isApplied: _save10Applied,
                                onTap: selectedItems.isEmpty
                                    ? null
                                    : () => _showCouponSheet(subtotal),
                              ),
                              const SizedBox(height: 14),
                              _OrderSummaryCard(
                                subtotal: subtotal,
                                shipping: shipping,
                                baseDiscount: baseDiscount,
                                couponDiscount: couponDiscount,
                                total: total,
                              ),
                              const SizedBox(height: 16),
                              _CheckoutButton(
                                total: total,
                                selectedCount: selectedCount,
                                onCheckout: selectedItems.isEmpty
                                    ? null
                                    : () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.checkout,
                                          arguments: {
                                            'cartItems': selectedItems,
                                          },
                                        ),
                              ),
                            ],
                          ),
                        ),
            ),
          ),
        );
      },
    );
  }

  void _syncSelection(List<CartItemModel> items) {
    final currentIds = items.map((item) => item.productId).toSet();

    if (items.isEmpty) {
      _selectedProductIds = <String>{};
      _selectionInitialized = false;
      return;
    }

    if (!_selectionInitialized) {
      _selectedProductIds = currentIds;
      _selectionInitialized = true;
      return;
    }

    _selectedProductIds = _selectedProductIds.intersection(currentIds);
  }

  void _toggleProductSelection(String productId) {
    setState(() {
      if (_selectedProductIds.contains(productId)) {
        _selectedProductIds.remove(productId);
      } else {
        _selectedProductIds.add(productId);
      }
    });
  }

  void _toggleSelectAll({
    required List<CartItemModel> items,
    required bool selectAll,
  }) {
    setState(() {
      _selectedProductIds =
          selectAll ? items.map((item) => item.productId).toSet() : <String>{};
    });
  }

  Future<void> _confirmClearCart(String userId) async {
    final confirmed = await _showConfirmDialog(
      title: 'Clear cart?',
      message: 'This will remove all products from your bag.',
      confirmText: 'Clear',
    );

    if (confirmed != true) return;

    try {
      await CartService.instance.clearCart(userId);
      if (mounted) {
        setState(() {
          _save10Applied = false;
          _selectedProductIds = <String>{};
          _selectionInitialized = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cart cleared')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to clear cart: $e')),
        );
      }
    }
  }

  Future<void> _confirmRemoveItem({
    required String userId,
    required CartItemModel item,
  }) async {
    final confirmed = await _showConfirmDialog(
      title: 'Remove item?',
      message: 'Remove ${item.name} from your cart?',
      confirmText: 'Remove',
    );

    if (confirmed != true) return;

    try {
      await CartService.instance.removeFromCart(
        userId: userId,
        productId: item.productId,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove item: $e')),
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmText,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  void _showCouponSheet(double subtotal) {
    _couponController.text = _save10Applied ? 'SAVE10' : '';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 46,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Apply Coupon Code',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Use SAVE10 for 10% off in this cart preview.',
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.local_offer_outlined),
                    hintText: 'Enter coupon code',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () {
                      final code = _couponController.text.trim().toUpperCase();
                      if (code != 'SAVE10') {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid coupon code'),
                          ),
                        );
                        return;
                      }

                      if (subtotal <= 0) return;
                      setState(() => _save10Applied = true);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Coupon SAVE10 applied')),
                      );
                    },
                    child: const Text(
                      'Apply',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CartContentFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _CartContentFrame({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = screenWidth >= 600 ? 1000.0 : double.infinity;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  final bool showBackButton;
  final int itemCount;
  final VoidCallback? onClear;

  const _CartHeader({
    required this.showBackButton,
    required this.itemCount,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton) ...[
          _RoundIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Cart',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                itemCount == 1
                    ? '1 item in your bag'
                    : '$itemCount items in your bag',
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        _RoundIconButton(
          icon: Icons.favorite_border,
          onTap: () => Navigator.pushNamed(context, AppRoutes.wishlist),
        ),
        const SizedBox(width: 8),
        _RoundIconButton(
          icon: Icons.delete_outline,
          onTap: onClear,
          isDisabled: onClear == null,
        ),
      ],
    );
  }
}

class _FreeShippingCard extends StatelessWidget {
  final double subtotal;
  final double shipping;
  final double target;

  const _FreeShippingCard({
    required this.subtotal,
    required this.shipping,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (target - subtotal).clamp(0.0, target);
    final progress = (subtotal / target).clamp(0.0, 1.0);
    final hasReachedTarget = remaining <= 0;
    final message = hasReachedTarget && shipping == 0
        ? 'You unlocked free shipping!'
        : hasReachedTarget
            ? 'You reached the deal target'
            : 'Add ${_money(remaining)} more to get free shipping';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryLight,
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.text,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: AppTheme.primary,
                    backgroundColor: AppTheme.border.withValues(alpha: .75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectAllRow extends StatelessWidget {
  final bool isSelected;
  final int selectedCount;
  final int totalCount;
  final VoidCallback onTap;

  const _SelectAllRow({
    required this.isSelected,
    required this.selectedCount,
    required this.totalCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            _SelectCircle(isSelected: isSelected),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Select All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.text,
                ),
              ),
            ),
            Text(
              '$selectedCount selected',
              style: const TextStyle(
                color: AppTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  final VoidCallback onContinueShopping;

  const _EmptyCartState({required this.onContinueShopping});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: .12),
                    blurRadius: 22,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: AppTheme.primary,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: AppTheme.text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Looks like you haven\'t added anything yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: onContinueShopping,
                child: const Text(
                  'Continue Shopping',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final String userId;
  final bool isSelected;
  final VoidCallback onSelectionChanged;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.userId,
    required this.isSelected,
    required this.onSelectionChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryLight.withValues(alpha: .34)
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected
              ? AppTheme.primary.withValues(alpha: .6)
              : AppTheme.border.withValues(alpha: .75),
          width: isSelected ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 41, right: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onSelectionChanged,
              child: _SelectCircle(isSelected: isSelected),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 104,
              height: 124,
              color: AppTheme.primaryLight.withValues(alpha: .55),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _CartProductImage(imageUrl: item.imageUrl),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 124,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.2,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.favorite_border,
                        color: AppTheme.primary,
                        size: 21,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _MetaChip(label: 'Size ${item.selectedSize}'),
                      if (item.category.isNotEmpty)
                        _MetaChip(label: item.category),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _money(item.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      _QuantityPill(
                        quantity: item.quantity,
                        onMinus: item.quantity <= 1
                            ? onRemove
                            : () => CartService.instance.updateQuantity(
                                  userId: userId,
                                  productId: item.productId,
                                  quantity: item.quantity - 1,
                                ),
                        onPlus: () => CartService.instance.updateQuantity(
                          userId: userId,
                          productId: item.productId,
                          quantity: item.quantity + 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: onRemove,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectCircle extends StatelessWidget {
  final bool isSelected;

  const _SelectCircle({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppTheme.primary : Colors.white,
        border: Border.all(
          color: isSelected ? AppTheme.primary : AppTheme.border,
          width: 1.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: .22),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: isSelected
          ? const Icon(
              Icons.check,
              size: 15,
              color: Colors.white,
            )
          : null,
    );
  }
}

class _CartProductImage extends StatelessWidget {
  final String imageUrl;

  const _CartProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.trim().isEmpty) {
      return const Icon(
        Icons.image_not_supported_outlined,
        color: AppTheme.primary,
      );
    }

    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.primary,
        ),
      );
    }

    return Image.asset(
      imageUrl,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.image_not_supported_outlined,
        color: AppTheme.primary,
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final String label;

  const _MetaChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppTheme.muted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _QuantityPill extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _QuantityPill({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        color: AppTheme.bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.remove,
            onTap: onMinus,
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: onPlus,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 30,
        height: 34,
        child: Icon(icon, size: 16, color: AppTheme.primary),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final bool isApplied;
  final VoidCallback? onTap;

  const _CouponCard({
    required this.isApplied,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Apply Coupon Code',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    onTap == null
                        ? 'Select items to use coupon'
                        : isApplied
                            ? 'SAVE10 applied'
                            : 'Tap to enter coupon',
                    style: TextStyle(
                      color: isApplied ? AppTheme.success : AppTheme.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.muted),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final double subtotal;
  final double shipping;
  final double baseDiscount;
  final double couponDiscount;
  final double total;

  const _OrderSummaryCard({
    required this.subtotal,
    required this.shipping,
    required this.baseDiscount,
    required this.couponDiscount,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final discount = baseDiscount + couponDiscount;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 16),
          _PriceRow(label: 'Subtotal', value: _money(subtotal)),
          _PriceRow(
            label: 'Shipping',
            value: shipping == 0 ? 'Free' : _money(shipping),
            valueColor: shipping == 0 ? AppTheme.success : null,
          ),
          _PriceRow(
            label: 'Discount',
            value: discount == 0 ? _money(0) : '- ${_money(discount)}',
            valueColor: discount > 0 ? AppTheme.success : null,
          ),
          const Divider(height: 26, color: AppTheme.border),
          _PriceRow(
            label: 'Total',
            value: _money(total),
            isTotal: true,
            valueColor: AppTheme.primary,
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? AppTheme.text : AppTheme.muted,
              fontSize: isTotal ? 17 : 14,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
          const Expanded(child: SizedBox.shrink()),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppTheme.text,
              fontSize: isTotal ? 19 : 14,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutButton extends StatelessWidget {
  final double total;
  final int selectedCount;
  final VoidCallback? onCheckout;

  const _CheckoutButton({
    required this.total,
    required this.selectedCount,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _money(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor:
                    onCheckout == null ? AppTheme.muted : AppTheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: onCheckout,
              icon: const Icon(Icons.lock_outline, size: 18),
              label: Text(
                selectedCount == 0
                    ? 'Select items to checkout'
                    : 'Proceed to Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isDisabled;

  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: isDisabled
              ? AppTheme.muted.withValues(alpha: .45)
              : AppTheme.text,
          size: 20,
        ),
      ),
    );
  }
}

String _money(double value) {
  final fixed = value.toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();

  for (var i = 0; i < whole.length; i++) {
    final indexFromEnd = whole.length - i;
    buffer.write(whole[i]);
    if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
      buffer.write(',');
    }
  }

  return 'Rs. ${buffer.toString()}.${parts.last}';
}
