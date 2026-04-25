import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../providers/cart_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/top_icon_button.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _payment = 0;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ResponsivePage(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 24),
            children: [
              Row(
                children: [
                  TopIconButton(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Checkout',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),

              const SizedBox(height: 12),
              const _Steps(),
              const SizedBox(height: 18),

              _Title(title: 'Delivery Address', action: 'Change'),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppTheme.primaryLight,
                      child: Icon(
                        Icons.location_on,
                        color: AppTheme.primary,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mohamed Rinas\nKachchakkodideevu-05\nKinniya, Trincomalee\nSri Lanka\nPhone : 0774491110',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Payment Method',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    _PaymentRow(
                      index: 0,
                      group: _payment,
                      icon: Icons.credit_card,
                      title: 'Credit / Debit Card',
                      right: 'VISA  ●●',
                      onTap: () => setState(() => _payment = 0),
                    ),
                    _PaymentRow(
                      index: 1,
                      group: _payment,
                      icon: Icons.payment,
                      title: 'UPI',
                      right: 'G Pay',
                      onTap: () => setState(() => _payment = 1),
                    ),
                    _PaymentRow(
                      index: 2,
                      group: _payment,
                      icon: Icons.wallet_outlined,
                      title: 'Wallets',
                      right: 'Paytm',
                      onTap: () => setState(() => _payment = 2),
                    ),
                    _PaymentRow(
                      index: 3,
                      group: _payment,
                      icon: Icons.payments_outlined,
                      title: 'Cash on Delivery',
                      right: '',
                      onTap: () => setState(() => _payment = 3),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Order Summary',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ...cart.items.map(
                          (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Container(
                                width: 54,
                                height: 54,
                                color: AppTheme.primaryLight.withValues(alpha: .35),
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: Image.asset(
                                    item.product.image,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${_itemName(item.product.name)}\nDusty Pink .M',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.25,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              'Qty: ${item.quantity}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Rs : ${item.total.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Divider(height: 12),

                    _SummaryRow(
                      label: 'Subtotal (${cart.count} items)',
                      value: cart.subtotal,
                    ),
                    _SummaryRow(
                      label: 'Shipping',
                      value: cart.shipping,
                    ),
                    _SummaryRow(
                      label: 'Discount',
                      value: cart.discount,
                      color: AppTheme.primary,
                    ),

                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: _SummaryRow(
                        label: 'Total Amount',
                        value: cart.total,
                        bold: true,
                        noPadding: true,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: AppTheme.primary,
                      size: 26,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Secure Payment\nYour payment details are safe with us.',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.lock_outline,
                      color: AppTheme.primaryLight,
                      size: 30,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              AppButton(
                text: 'Place Order',
                onPressed: cart.items.isEmpty
                    ? null
                    : () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.success,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _itemName(String name) {
    return name.contains('Laverna') ? 'Wrap Midi Dress' : name;
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _Step(
            icon: Icons.location_on,
            text: 'Address',
            active: true,
          ),
        ),
        Expanded(
          child: Divider(
            thickness: 2,
            color: AppTheme.border,
          ),
        ),
        Expanded(
          child: _Step(
            icon: Icons.credit_card,
            text: 'Payment',
          ),
        ),
        Expanded(
          child: Divider(
            thickness: 2,
            color: AppTheme.border,
          ),
        ),
        Expanded(
          child: _Step(
            icon: Icons.receipt_long,
            text: 'Review',
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;

  const _Step({
    required this.icon,
    required this.text,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: active ? AppTheme.primary : AppTheme.muted,
          size: 23,
        ),
        Text(
          text,
          style: TextStyle(
            color: active ? AppTheme.primary : AppTheme.muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  final String title;
  final String action;

  const _Title({
    required this.title,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const Spacer(),
        Text(
          action,
          style: const TextStyle(
            color: AppTheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final int index;
  final int group;
  final IconData icon;
  final String title;
  final String right;
  final VoidCallback onTap;

  const _PaymentRow({
    required this.index,
    required this.group,
    required this.icon,
    required this.title,
    required this.right,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool selected = index == group;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: index == 3
                  ? Colors.transparent
                  : AppTheme.border.withValues(alpha: .8),
            ),
          ),
        ),
        child: Row(
          children: [
            _CustomRadio(selected: selected),
            const SizedBox(width: 10),

            Icon(
              icon,
              color: selected ? AppTheme.primary : AppTheme.muted,
              size: 20,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 12),
              ),
            ),

            if (right.isNotEmpty)
              Text(
                right,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: index == 0 ? Colors.blue : AppTheme.text,
                ),
              ),

            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

class _CustomRadio extends StatelessWidget {
  final bool selected;

  const _CustomRadio({
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17,
      height: 17,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppTheme.primary : AppTheme.muted,
          width: 1.2,
        ),
      ),
      child: selected
          ? Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.primary,
        ),
      )
          : null,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;
  final Color? color;
  final bool noPadding;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
    this.noPadding = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: noPadding ? 0 : 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            'Rs : ${value.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}