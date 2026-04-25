import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/demo_data.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isSmall = size.width < 380;
    final horizontal = isSmall ? 14.0 : 16.0;

    final featured = <Product>[
      DemoData.products[1],
      DemoData.products[6],
      DemoData.products[0],
      DemoData.products[3],
    ];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListView(
              padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 96),
              children: [
                const _Header(),
                const SizedBox(height: 16),
                const _SearchBar(),
                const SizedBox(height: 18),
                _SectionTitle(
                  title: 'Shop by Categories',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.products,
                    arguments: 'All',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 152,
                  child: Row(
                    children: const [
                      Expanded(
                        child: _CategoryCard(
                          title: 'Men',
                          items: '1200+ Items',
                          image: 'assets/images/products/category_men.jpg',
                          icon: Icons.checkroom_outlined,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _CategoryCard(
                          title: 'Girls',
                          items: '1800+ Items',
                          image: 'assets/images/products/category_girls.jpg',
                          icon: Icons.dry_cleaning_outlined,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _CategoryCard(
                          title: 'Kids',
                          items: '950+ Items',
                          image: 'assets/images/products/category_kids.jpg',
                          icon: Icons.checkroom_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _PromoBanner(
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.products,
                    arguments: 'Women',
                  ),
                ),
                const SizedBox(height: 8),
                const _Dots(),
                const SizedBox(height: 14),
                _SectionTitle(
                  title: 'Featured For You',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.products,
                    arguments: 'All',
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: isSmall ? 128 : 134,
                  child: Row(
                    children: [
                      for (int i = 0; i < featured.length; i++) ...[
                        Expanded(child: _FeaturedProductCard(product: featured[i])),
                        if (i != featured.length - 1) const SizedBox(width: 9),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const _BenefitsBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().count;

    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, Rinas 👋',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  color: AppTheme.text,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'What are you looking for today?',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 26,
          height: 30,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Align(
                alignment: Alignment.center,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_none,
                    size: 21,
                    color: AppTheme.text,
                  ),
                ),
              ),
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  width: 14,
                  height: 14,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${cartCount == 0 ? 3 : cartCount}',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const CircleAvatar(
            backgroundImage: AssetImage(DemoData.profileImage),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.search),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: AppTheme.muted, size: 19),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Search for products, brands and more...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.tune, color: AppTheme.primary, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SectionTitle({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'serif',
            fontSize: 17.8,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Text(
                  'See All',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 1),
                Icon(
                  Icons.chevron_right,
                  color: AppTheme.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String items;
  final String image;
  final IconData icon;

  const _CategoryCard({
    required this.title,
    required this.items,
    required this.image,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.products,
        arguments: title == 'Girls' ? 'Women' : title,
      ),
      child: Container(
        height: 152,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .96),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.border.withValues(alpha: .95)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .035),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 86,
                  height: 86,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFE8EC),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      image,
                      width: 86,
                      height: 86,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: 27,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .06),
                          blurRadius: 7,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.primary,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                items,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 140,
          width: double.infinity,
          child: Image.asset(
            'assets/images/banners/home_collection_exact.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
            (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: i == 0 ? AppTheme.primary : AppTheme.border,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _FeaturedProductCard extends StatelessWidget {
  final Product product;

  const _FeaturedProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final isWish = wishlist.contains(product.id);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.productDetails,
        arguments: product,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border.withValues(alpha: .9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(7, 22, 7, 8),
                child: Image.asset(
                  product.image,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
            Positioned(
              right: 7,
              top: 7,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.read<WishlistProvider>().toggle(product.id),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      isWish ? Icons.favorite : Icons.favorite_border,
                      color: AppTheme.primary,
                      size: 22,
                    ),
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

class _BenefitsBar extends StatelessWidget {
  const _BenefitsBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border.withValues(alpha: .9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        children: [
          Expanded(
            child: _Benefit(
              icon: Icons.local_shipping_outlined,
              title: 'Free Delivery',
              sub: 'On orders over \$50',
            ),
          ),
          _BarDivider(),
          Expanded(
            child: _Benefit(
              icon: Icons.refresh,
              title: 'Easy Returns',
              sub: 'Within 7 days',
            ),
          ),
          _BarDivider(),
          Expanded(
            child: _Benefit(
              icon: Icons.verified_user_outlined,
              title: 'Secure Payment',
              sub: '100% protected',
            ),
          ),
          _BarDivider(),
          Expanded(
            child: _Benefit(
              icon: Icons.headset_mic_outlined,
              title: '24/7 Support',
              sub: "We’re here to help",
            ),
          ),
        ],
      ),
    );
  }
}

class _BarDivider extends StatelessWidget {
  const _BarDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 50,
      color: AppTheme.border,
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;

  const _Benefit({
    required this.icon,
    required this.title,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.primary, size: 19),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 9.6,
                fontWeight: FontWeight.w700,
                color: AppTheme.text,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7.1,
              color: AppTheme.muted,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}