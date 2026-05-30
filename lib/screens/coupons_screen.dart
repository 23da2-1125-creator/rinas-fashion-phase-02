import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coupons = [
      ('WELCOME10', '10% off your first order', 'Available'),
      ('FASHION500', 'Rs 500 off orders over Rs 10,000', 'Available'),
      ('OLDSTYLE', 'Expired seasonal offer', 'Expired'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('My Coupons')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Available Coupons',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...coupons
              .where((coupon) => coupon.$3 == 'Available')
              .map((coupon) => _CouponCard(coupon: coupon)),
          const SizedBox(height: 20),
          const Text('Expired Coupons',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...coupons
              .where((coupon) => coupon.$3 == 'Expired')
              .map((coupon) => _CouponCard(coupon: coupon, expired: true)),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final (String, String, String) coupon;
  final bool expired;

  const _CouponCard({required this.coupon, this.expired = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: expired ? const Color(0xFFF7F1F2) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryLight,
            child: Icon(expired ? Icons.timer_off : Icons.local_offer_outlined,
                color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(coupon.$1,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(coupon.$2, style: const TextStyle(color: AppTheme.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
