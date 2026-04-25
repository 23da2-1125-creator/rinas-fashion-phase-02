import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/quantity_selector.dart';

class CartScreen extends StatelessWidget {
  final bool showAppBar;

  const CartScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: showAppBar ? AppBar(title: const Text('My Cart')) : null,
      body: SafeArea(
        child: ResponsivePage(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: cart.items.isEmpty
              ? EmptyState(
            title: 'Your cart is empty',
            subtitle: 'Add some products and they will appear here.',
            icon: Icons.shopping_cart_outlined,
            onAction: () => Navigator.pushNamed(
              context,
              AppRoutes.products,
            ),
          )
              : ListView(
            padding: const EdgeInsets.fromLTRB(0, 18, 0, 92),
            children: [
              if (!showAppBar)
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'My Cart',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.favorite_border),
                    ),
                    IconButton(
                      onPressed: cart.clear,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),

              Text(
                '${cart.count} Items',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 14),

              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .08),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer,
                      color: AppTheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'You are Rs 200.00 away from FREE shipping!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11),
                          ),
                          SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: .72,
                            minHeight: 4,
                            color: AppTheme.primary,
                            backgroundColor: AppTheme.border,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Rs :20.00',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              ...cart.items.map((item) => _CartItem(item: item)),

              Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .07),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Text(
                      'Apply Coupon code',
                      style: TextStyle(fontSize: 17),
                    ),
                    Spacer(),
                    Icon(Icons.chevron_right),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _PriceRow(
                      label: 'Subtotal (${cart.count} items)',
                      value: cart.subtotal,
                    ),
                    _PriceRow(
                      label: 'Shipping',
                      value: cart.shipping,
                    ),
                    const SizedBox(height: 12),
                    _PriceRow(
                      label: 'Total',
                      value: cart.total,
                      bold: true,
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      text: 'Proceed to Checkout',
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.checkout,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartItem extends StatelessWidget {
  final CartItem item;

  const _CartItem({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 96,
              height: 96,
              color: AppTheme.primaryLight.withValues(alpha: .28),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Image.asset(
                  item.product.image,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _name(item.product.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.favorite_border,
                      color: AppTheme.primary,
                      size: 21,
                    ),
                  ],
                ),

                const SizedBox(height: 3),

                Text(
                  'Dusty Pink / ${item.size}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 10.5,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'RS : ${item.product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    QuantitySelector(
                      value: item.quantity,
                      onMinus: () => cart.decrease(item),
                      onPlus: () => cart.increase(item),
                    ),
                    Text(
                      'RS : ${item.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    InkWell(
                      onTap: () => cart.remove(item),
                      child: const Icon(
                        Icons.cancel_outlined,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _name(String n) {
    return n.contains('Laverna') ? 'Wrap Midi Dress' : n;
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            'Rs : ${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: bold ? 16 : 14,
              color: bold ? AppTheme.primary : AppTheme.text,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}