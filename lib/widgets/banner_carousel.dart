import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final PageController _controller = PageController();
  int _current = 0;
  Timer? _timer;

  static const List<_BannerItem> _items = [
    _BannerItem(
      title: 'Spring / Summer 2026',
      subtitle: 'Fresh styles. New vibes.',
      button: 'Shop Now',
      image: 'assets/images/banners/home_collection_exact.jpg',
      routeArgument: 'women_dress',
      colors: [Color(0xFFFFE8EF), Color(0xFFFFC4D4)],
    ),
    _BannerItem(
      title: 'New Arrivals',
      subtitle: 'Latest outfits just landed',
      button: 'Explore Now',
      image: 'assets/images/banners/collection.jpg',
      routeArgument: 'All',
      colors: [Color(0xFFF7F2F3), Color(0xFFE8D6DC)],
    ),
    _BannerItem(
      title: 'Weekend Sale',
      subtitle: 'Up to 50% OFF selected styles',
      button: 'Grab Deal',
      image: 'assets/images/banners/sale.jpg',
      routeArgument: 'All',
      colors: [Color(0xFFFFF0D8), Color(0xFFFFB8A8)],
    ),
    _BannerItem(
      title: 'Premium Accessories',
      subtitle: 'Watches, bags and jewelry for every look',
      button: 'View Collection',
      image: 'assets/images/categories/accessories.jpg',
      routeArgument: 'accessories',
      colors: [Color(0xFFF5EDF1), Color(0xFFD8C3CB)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _next());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (!_controller.hasClients) return;
    final next = (_current + 1) % _items.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _previous() {
    if (!_controller.hasClients) return;
    final previous = (_current - 1 + _items.length) % _items.length;
    _controller.animateToPage(
      previous,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _openBanner(_BannerItem item) {
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: item.routeArgument,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final height = isWide ? 250.0 : 168.0;

        return Column(
          children: [
            SizedBox(
              height: height,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: _items.length,
                    onPageChanged: (value) => setState(() => _current = value),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return _BannerCard(
                        item: item,
                        height: height,
                        isWide: isWide,
                        onTap: () => _openBanner(item),
                      );
                    },
                  ),
                  Positioned(
                    left: 8,
                    top: 0,
                    bottom: 0,
                    child: _ArrowButton(
                      icon: Icons.chevron_left,
                      onTap: _previous,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: _ArrowButton(
                      icon: Icons.chevron_right,
                      onTap: _next,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _items.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _current == index ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color:
                        _current == index ? AppTheme.primary : AppTheme.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BannerCard extends StatelessWidget {
  final _BannerItem item;
  final double height;
  final bool isWide;
  final VoidCallback onTap;

  const _BannerCard({
    required this.item,
    required this.height,
    required this.isWide,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Ink(
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: item.colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: isWide ? 520 : 172,
                    child: Image.asset(
                      item.image,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            item.colors.first,
                            item.colors.first.withValues(alpha: .90),
                            item.colors.first.withValues(alpha: .12),
                          ],
                          stops: const [0, .48, 1],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 34 : 22,
                      isWide ? 30 : 20,
                      isWide ? 34 : 22,
                      isWide ? 28 : 18,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 460 : 210,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: isWide ? 34 : 21,
                                height: 1.02,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.text,
                              ),
                            ),
                            SizedBox(height: isWide ? 12 : 7),
                            Text(
                              item.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.text.withValues(alpha: .72),
                                fontSize: isWide ? 15 : 10.5,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: isWide ? 18 : 12),
                            _BannerButton(text: item.button),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerButton extends StatelessWidget {
  final String text;

  const _BannerButton({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: .88),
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

class _BannerItem {
  final String title;
  final String subtitle;
  final String button;
  final String image;
  final String routeArgument;
  final List<Color> colors;

  const _BannerItem({
    required this.title,
    required this.subtitle,
    required this.button,
    required this.image,
    required this.routeArgument,
    required this.colors,
  });
}
