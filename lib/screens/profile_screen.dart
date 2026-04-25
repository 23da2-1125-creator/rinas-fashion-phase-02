import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../data/demo_data.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ResponsivePage(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 92),
            children: [
              Row(children: [
                const Expanded(child: Text('My Profile', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.w900))),
                Stack(children: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none, size: 25)), const Positioned(right: 8, top: 7, child: CircleAvatar(radius: 8, backgroundColor: AppTheme.primary, child: Text('2', style: TextStyle(fontSize: 9, color: Colors.white))))]),
                IconButton(onPressed: () {}, icon: const Icon(Icons.settings_outlined, size: 25)),
              ]),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                    child: Row(children: const [
                      CircleAvatar(radius: 44, backgroundImage: AssetImage(DemoData.profileImage)),
                      SizedBox(width: 18),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Mohamed Rinas', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), SizedBox(height: 8), Text('rinas@example.com', style: TextStyle(color: AppTheme.muted, fontSize: 13)), SizedBox(height: 3), Text('+94 77449 1110', style: TextStyle(color: AppTheme.muted, fontSize: 13))])),
                    ]),
                  ),
                  Container(height: 1, color: Colors.white.withOpacity(.65)),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(children: [
                      Expanded(child: _Stat(icon: Icons.shopping_bag_outlined, number: '12', text: 'Orders')),
                      _Divider(),
                      Expanded(child: _Stat(icon: Icons.favorite_border, number: '24', text: 'Wishlist')),
                      _Divider(),
                      Expanded(child: _Stat(icon: Icons.location_on_outlined, number: '3', text: 'Addresses')),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              const _Title(title: 'My Orders', action: 'View All'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
                child: const Row(children: [
                  Expanded(child: _Order(icon: Icons.inventory_2_outlined, text: 'All Orders')),
                  Expanded(child: _Order(icon: Icons.account_balance_wallet_outlined, text: 'Processing')),
                  Expanded(child: _Order(icon: Icons.local_shipping_outlined, text: 'Shipped')),
                  Expanded(child: _Order(icon: Icons.shopping_bag_outlined, text: 'Delivered')),
                  Expanded(child: _Order(icon: Icons.history, text: 'Returns')),
                ]),
              ),
              const SizedBox(height: 18),
              const _Title(title: 'My Account'),
              const SizedBox(height: 10),
              _Menu(items: [
                _MenuItem(Icons.person_outline, 'Personal Information', () {}),
                _MenuItem(Icons.location_on_outlined, 'My Addresses', () {}),
                _MenuItem(Icons.credit_card, 'Payment Methods', () {}),
                _MenuItem(Icons.favorite_border, 'Wishlist', () => Navigator.pushNamed(context, AppRoutes.wishlist)),
                _MenuItem(Icons.local_offer_outlined, 'My Coupons', () {}),
              ]),
              const SizedBox(height: 18),
              const _Title(title: 'Support'),
              const SizedBox(height: 10),
              _Menu(items: [
                _MenuItem(Icons.headset_mic_outlined, 'Help Center', () {}),
                _MenuItem(Icons.chat_bubble_outline, 'Contact Us', () {}),
                _MenuItem(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
                _MenuItem(Icons.description_outlined, 'Terms & Conditions', () {}),
              ]),
              const SizedBox(height: 16),
              Container(
                height: 48,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTheme.border)),
                child: TextButton.icon(onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false), icon: const Icon(Icons.logout, color: AppTheme.primary), label: const Text('Logout', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w800))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget { const _Divider(); @override Widget build(BuildContext context) => Container(width: 1, height: 40, color: Colors.white.withOpacity(.9)); }

class _Stat extends StatelessWidget {
  final IconData icon;
  final String number;
  final String text;
  const _Stat({required this.icon, required this.number, required this.text});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [CircleAvatar(radius: 18, backgroundColor: Colors.white, child: Icon(icon, color: AppTheme.primary, size: 18)), const SizedBox(width: 8), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(number, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)), Text(text, style: const TextStyle(fontSize: 10, color: AppTheme.text))])]);
}

class _Title extends StatelessWidget {
  final String title;
  final String? action;
  const _Title({required this.title, this.action});
  @override
  Widget build(BuildContext context) => Row(children: [Text(title, style: const TextStyle(fontFamily: 'serif', fontSize: 19, fontWeight: FontWeight.w900)), const Spacer(), if (action != null) Text(action!, style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w700)), if (action != null) const Icon(Icons.chevron_right, color: AppTheme.primary, size: 16)]);
}

class _Order extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Order({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Column(children: [Icon(icon, size: 23), const SizedBox(height: 8), Text(text, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600))]);
}

class _MenuItem { final IconData icon; final String title; final VoidCallback onTap; _MenuItem(this.icon, this.title, this.onTap); }

class _Menu extends StatelessWidget {
  final List<_MenuItem> items;
  const _Menu({required this.items});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border)),
        child: Column(children: List.generate(items.length, (index) {
          final item = items[index];
          return Column(children: [
            ListTile(
              dense: true,
              minLeadingWidth: 28,
              leading: CircleAvatar(radius: 15, backgroundColor: AppTheme.primaryLight, child: Icon(item.icon, size: 16, color: AppTheme.text)),
              title: Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: item.onTap,
            ),
            if (index != items.length - 1) Divider(height: 1, color: AppTheme.border.withOpacity(.6)),
          ]);
        })),
      );
}
