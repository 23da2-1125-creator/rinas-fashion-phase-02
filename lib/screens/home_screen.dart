import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/product_catalog.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../services/product_service.dart';
import '../services/user_service.dart';
import '../widgets/home_banner_carousel.dart';
import '../widgets/product_image.dart';
import '../widgets/user_profile_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _pageScrollController = ScrollController();

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isSmall = size.width < 380;
    final featuredStream = ProductService.instance.streamFeaturedProducts();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F8),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          color: const Color(0xFFFFF8F8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final maxWidth = width < 600
                  ? 430.0
                  : width < 1024
                      ? 900.0
                      : 1280.0;
              final horizontal = width < 600
                  ? 16.0
                  : width < 1024
                      ? 24.0
                      : 40.0;
              final showPageScrollbar = width >= 600;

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
                  trackBorderColor: WidgetStateProperty.all(
                    Colors.transparent,
                  ),
                ),
                child: Scrollbar(
                  controller: _pageScrollController,
                  thumbVisibility: showPageScrollbar,
                  trackVisibility: showPageScrollbar,
                  interactive: true,
                  scrollbarOrientation: ScrollbarOrientation.right,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        child: ListView(
                          controller: _pageScrollController,
                          primary: false,
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: ClampingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(0, 18, 0, 96),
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
                            _ShopByCategoriesSection(isSmall: isSmall),
                            const SizedBox(height: 16),
                            const HomeBannerCarousel(),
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
                            _FeaturedProductsSection(
                              stream: featuredStream,
                              isSmall: isSmall,
                            ),
                            const SizedBox(height: 14),
                            const _BenefitsBar(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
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
        Expanded(
          child: StreamBuilder(
            stream: UserService.instance.streamCurrentUser(),
            builder: (context, snapshot) {
              final isLoading =
                  snapshot.connectionState == ConnectionState.waiting;
              final name = snapshot.data?.name.trim() ?? '';
              final greeting = isLoading
                  ? 'Hello'
                  : name.isNotEmpty
                      ? 'Hello, $name'
                      : 'Hello, User';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      color: AppTheme.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'What are you looking for today?',
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      height: 1.1,
                    ),
                  ),
                ],
              );
            },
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
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.notifications),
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
        InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          child: Container(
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
            child: const Center(child: UserProfileAvatar(radius: 17)),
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

  const _SectionTitle({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.1,
              color: AppTheme.text,
            ),
          ),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: const Padding(
            padding: EdgeInsets.fromLTRB(10, 5, 2, 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'See All',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 1),
                Icon(Icons.chevron_right, color: AppTheme.primary, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final ProductCategoryData category;

  const _CategoryCard({required this.category});

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _hovered = false;
  bool _pressed = false;

  void _openCategory() {
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: widget.category.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? .97 : (_hovered ? 1.04 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: _openCategory,
        child: AnimatedScale(
          scale: scale,
          duration: Duration(milliseconds: _pressed ? 180 : 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: 152,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .96),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.border.withValues(alpha: .95)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: _hovered ? .09 : .035),
                  blurRadius: _hovered ? 18 : 10,
                  offset: Offset(0, _hovered ? 9 : 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CategoryImageFrame(
                  imagePath: widget.category.image,
                  lifted: _hovered || _pressed,
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.category.name,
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
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'New styles',
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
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
        ),
      ),
    );
  }
}

class _CategoryImageFrame extends StatelessWidget {
  final String imagePath;
  final bool lifted;

  const _CategoryImageFrame({
    required this.imagePath,
    required this.lifted,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: 86,
      height: 86,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFF7F9),
            Color(0xFFFFE4EA),
            Color(0xFFFFCBD6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE65471).withValues(
              alpha: lifted ? .22 : .14,
            ),
            blurRadius: lifted ? 18 : 12,
            offset: Offset(0, lifted ? 8 : 5),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: .9),
            blurRadius: 8,
            offset: const Offset(-3, -3),
          ),
        ],
      ),
      child: Transform(
        transform: Matrix4.identity()
          ..setEntry(3, 2, .001)
          ..rotateX(lifted ? -0.08 : -0.04)
          ..rotateY(lifted ? 0.08 : 0.04),
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const Center(
              child: Text(
                'Image',
                style: TextStyle(
                  color: Color(0xFFE65471),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopByCategoriesSection extends StatefulWidget {
  final bool isSmall;

  const _ShopByCategoriesSection({required this.isSmall});

  @override
  State<_ShopByCategoriesSection> createState() =>
      _ShopByCategoriesSectionState();
}

class _ShopByCategoriesSectionState extends State<_ShopByCategoriesSection> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollBy(double offset) {
    if (!_controller.hasClients) return;
    final target = (_controller.offset + offset).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );

    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = widget.isSmall ? 104.0 : 116.0;
    final scrollAmount = cardWidth + 10;

    return SizedBox(
      height: 178,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView.separated(
            controller: _controller,
            primary: false,
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(2, 12, 46, 14),
            itemCount: ProductCatalog.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = ProductCatalog.categories[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: SizedBox(
                  width: cardWidth,
                  child: _CategoryCard(category: category),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: _CategoryArrowButton(
              icon: Icons.chevron_left,
              onTap: () => _scrollBy(-scrollAmount),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: _CategoryArrowButton(
              icon: Icons.chevron_right,
              onTap: () => _scrollBy(scrollAmount),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryArrowButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: .92),
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: .12),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(icon, color: AppTheme.primary, size: 21),
          ),
        ),
      ),
    );
  }
}

class _FeaturedProductCard extends StatelessWidget {
  final ProductModel product;

  const _FeaturedProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final isWish = wishlist.contains(product.id);
    final isSmall = MediaQuery.sizeOf(context).width < 380;
    final imageHeight = isSmall ? 142.0 : 150.0;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.productDetails,
        arguments: product,
      ),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border.withValues(alpha: .65)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F2F3),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: _FeaturedImage(url: product.imageUrl),
                    ),
                  ),
                  Positioned(
                    right: 7,
                    top: 7,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: Colors.black.withValues(alpha: .12),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () =>
                            context.read<WishlistProvider>().toggle(product.id),
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(
                            isWish ? Icons.favorite : Icons.favorite_border,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppTheme.text,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Rs ${product.price.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
                const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
                const SizedBox(width: 2),
                Text(
                  product.displayRating.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.text,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedProductsSection extends StatefulWidget {
  final Stream<List<ProductModel>> stream;
  final bool isSmall;

  const _FeaturedProductsSection({
    required this.stream,
    required this.isSmall,
  });

  @override
  State<_FeaturedProductsSection> createState() =>
      _FeaturedProductsSectionState();
}

class _FeaturedProductsSectionState extends State<_FeaturedProductsSection> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollBy(double offset) {
    if (!_controller.hasClients) return;
    final target = (_controller.offset + offset).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );

    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      if (event is! PointerScrollEvent || !_controller.hasClients) return;

      final delta = event.scrollDelta.dy.abs() > event.scrollDelta.dx.abs()
          ? event.scrollDelta.dy
          : event.scrollDelta.dx;
      final target = (_controller.offset + delta).clamp(
        0.0,
        _controller.position.maxScrollExtent,
      );

      _controller.jumpTo(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.isSmall ? 228.0 : 238.0;
    final cardWidth = widget.isSmall ? 150.0 : 158.0;
    final scrollAmount = cardWidth + 14;

    return SizedBox(
      height: height,
      child: StreamBuilder<List<ProductModel>>(
        stream: widget.stream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return const Center(
              child: Text(
                'Unable to load products. Please check Firestore products collection.',
                textAlign: TextAlign.center,
              ),
            );
          }

          final list = snap.data ?? [];
          if (list.isEmpty) {
            return const Center(
                child: Text('No featured products at the moment'));
          }

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Listener(
                onPointerSignal: _handlePointerSignal,
                child: ListView.separated(
                  controller: _controller,
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.only(
                    left: 2,
                    right: 46,
                    bottom: 8,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => SizedBox(
                    width: cardWidth,
                    child: _FeaturedProductCard(product: list[i]),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 8,
                child: _FeaturedArrowButton(
                  icon: Icons.chevron_left,
                  onTap: () => _scrollBy(-scrollAmount),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 8,
                child: _FeaturedArrowButton(
                  icon: Icons.chevron_right,
                  onTap: () => _scrollBy(scrollAmount),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FeaturedArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FeaturedArrowButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: .92),
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: .12),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, color: AppTheme.primary, size: 22),
          ),
        ),
      ),
    );
  }
}

class _FeaturedImage extends StatelessWidget {
  final String url;
  const _FeaturedImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return ProductImage(imageUrl: url, fit: BoxFit.cover);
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
              sub: 'We are here to help',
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
    return Container(width: 1, height: 50, color: AppTheme.border);
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;

  const _Benefit({required this.icon, required this.title, required this.sub});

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
