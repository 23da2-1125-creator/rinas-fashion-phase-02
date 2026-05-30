import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/responsive.dart';
import '../models/user_model.dart';
import '../providers/wishlist_provider.dart';
import '../services/auth_service.dart';
import '../services/seed_service.dart';
import '../services/user_service.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/user_profile_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await AuthService.instance.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  Future<void> _seedProducts(BuildContext context) async {
    try {
      final result = await SeedService.instance.seedProducts();
      if (!context.mounted) return;
      final message = result.inserted
          ? 'Seed complete: ${result.insertedCount} products added.'
          : 'Seed complete: products already up to date.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 5)),
      );
    } on FirebaseException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Seed failed: ${e.code}. ${e.message ?? 'Check Firestore setup.'}',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Seed failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: ResponsivePage(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: StreamBuilder<AppUser?>(
            stream: UserService.instance.streamCurrentUser(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final user = snapshot.data;
              return ListView(
                padding: const EdgeInsets.fromLTRB(0, 20, 0, 92),
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'My Profile',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.editProfile,
                          arguments: user,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ProfileCard(user: user),
                  const SizedBox(height: 20),
                  const _Title(title: 'My Orders'),
                  const SizedBox(height: 10),
                  _OrdersPanel(),
                  const SizedBox(height: 18),
                  const _Title(title: 'My Account'),
                  const SizedBox(height: 10),
                  _Menu(items: [
                    _MenuItem(
                      Icons.person_outline,
                      'Personal Information',
                      () => Navigator.pushNamed(
                        context,
                        AppRoutes.editProfile,
                        arguments: user,
                      ),
                    ),
                    _MenuItem(
                      Icons.location_on_outlined,
                      'My Addresses',
                      () => Navigator.pushNamed(context, AppRoutes.addresses),
                    ),
                    _MenuItem(
                      Icons.credit_card,
                      'Payment Methods',
                      () => Navigator.pushNamed(context, AppRoutes.payments),
                    ),
                    _MenuItem(
                      Icons.favorite_border,
                      'Wishlist',
                      () => Navigator.pushNamed(context, AppRoutes.wishlist),
                    ),
                    _MenuItem(
                      Icons.local_offer_outlined,
                      'My Coupons',
                      () => Navigator.pushNamed(context, AppRoutes.coupons),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  const _Title(title: 'Support'),
                  const SizedBox(height: 10),
                  _Menu(items: [
                    _MenuItem(
                      Icons.headset_mic_outlined,
                      'Help Center',
                      () => Navigator.pushNamed(
                        context,
                        AppRoutes.supportInfo,
                        arguments: 'Help Center',
                      ),
                    ),
                    _MenuItem(
                      Icons.chat_bubble_outline,
                      'Contact Us',
                      () => Navigator.pushNamed(
                        context,
                        AppRoutes.supportInfo,
                        arguments: 'Contact Us',
                      ),
                    ),
                    _MenuItem(
                      Icons.privacy_tip_outlined,
                      'Privacy Policy',
                      () => Navigator.pushNamed(
                        context,
                        AppRoutes.supportInfo,
                        arguments: 'Privacy Policy',
                      ),
                    ),
                    _MenuItem(
                      Icons.description_outlined,
                      'Terms & Conditions',
                      () => Navigator.pushNamed(
                        context,
                        AppRoutes.supportInfo,
                        arguments: 'Terms & Conditions',
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _ActionButton(
                    icon: Icons.cloud_upload_outlined,
                    label: 'Seed Products',
                    onTap: () => _seedProducts(context),
                  ),
                  const SizedBox(height: 10),
                  _ActionButton(
                    icon: Icons.logout,
                    label: 'Logout',
                    onTap: () => _logout(context),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AppUser? user;

  const _ProfileCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final wishlistCount = context.watch<WishlistProvider>().ids.length;
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.editProfile,
        arguments: user,
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () =>
                        context.read<ProfileViewModel>().showPhotoOptions(
                              context,
                            ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const UserProfileAvatar(radius: 44),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name.isNotEmpty == true
                              ? user!.name
                              : 'Rinas Fashion Customer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user?.email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          user?.phone?.isNotEmpty == true
                              ? user!.phone!
                              : 'Add phone number',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.primary),
                ],
              ),
            ),
            Container(height: 1, color: Colors.white.withValues(alpha: .65)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: _StatStream(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Orders',
                      stream: UserService.instance.streamOrderCount(),
                    ),
                  ),
                  const _Divider(),
                  Expanded(
                    child: _Stat(
                      icon: Icons.favorite_border,
                      number: '$wishlistCount',
                      text: 'Wishlist',
                    ),
                  ),
                  const _Divider(),
                  Expanded(
                    child: _StatStream(
                      icon: Icons.location_on_outlined,
                      label: 'Addresses',
                      stream: UserService.instance.streamAddressCount(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersPanel extends StatelessWidget {
  final items = const [
    ('All', Icons.inventory_2_outlined),
    ('Processing', Icons.account_balance_wallet_outlined),
    ('Shipped', Icons.local_shipping_outlined),
    ('Delivered', Icons.shopping_bag_outlined),
    ('Returns', Icons.history),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: items
            .map(
              (item) => Expanded(
                child: _Order(
                  icon: item.$2,
                  text: item.$1,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.orders,
                    arguments: item.$1,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Container(
      width: 1, height: 40, color: Colors.white.withValues(alpha: .9));
}

class _StatStream extends StatelessWidget {
  final IconData icon;
  final String label;
  final Stream<int> stream;

  const _StatStream({
    required this.icon,
    required this.label,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (_, snapshot) => _Stat(
        icon: icon,
        number: '${snapshot.data ?? 0}',
        text: label,
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String number;
  final String text;

  const _Stat({
    required this.icon,
    required this.number,
    required this.text,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(icon, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppTheme.text),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Title extends StatelessWidget {
  final String title;

  const _Title({required this.title});

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          fontFamily: 'serif',
          fontSize: 19,
          fontWeight: FontWeight.w900,
        ),
      );
}

class _Order extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _Order({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 23),
            const SizedBox(height: 8),
            Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  _MenuItem(this.icon, this.title, this.onTap);
}

class _Menu extends StatelessWidget {
  final List<_MenuItem> items;

  const _Menu({required this.items});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: List.generate(items.length, (index) {
            final item = items[index];
            return Column(
              children: [
                ListTile(
                  dense: true,
                  minLeadingWidth: 28,
                  leading: CircleAvatar(
                    radius: 15,
                    backgroundColor: AppTheme.primaryLight,
                    child: Icon(item.icon, size: 16, color: AppTheme.text),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: item.onTap,
                ),
                if (index != items.length - 1)
                  Divider(
                    height: 1,
                    color: AppTheme.border.withValues(alpha: .6),
                  ),
              ],
            );
          }),
        ),
      );
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: AppTheme.primary),
        label: Text(
          label,
          style: const TextStyle(
            color: AppTheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
