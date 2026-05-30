import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/home_banner_data.dart';
import '../models/home_banner_model.dart';

class HomeBannerCarousel extends StatefulWidget {
  const HomeBannerCarousel({super.key});

  @override
  State<HomeBannerCarousel> createState() => _HomeBannerCarouselState();
}

class _HomeBannerCarouselState extends State<HomeBannerCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  Timer? _autoSlideTimer;

  static const List<HomeBannerItem> _banners = HomeBannerData.items;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _goToPage(_currentIndex + 1),
    );
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients) return;
    final target = index % _banners.length;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _openBanner(HomeBannerItem banner) {
    Navigator.pushNamed(
      context,
      AppRoutes.products,
      arguments: banner.categoryName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 900;
        final isTablet = width >= 600 && width < 900;
        final height = isDesktop ? 312.0 : (isTablet ? 252.0 : 204.0);
        final arrowOffset = isDesktop ? 16.0 : 8.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _banners.length,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      final banner = _banners[index];
                      return _HomeBannerCard(
                        banner: banner,
                        height: height,
                        isDesktop: isDesktop,
                        isTablet: isTablet,
                        onTap: () => _openBanner(banner),
                      );
                    },
                  ),
                  Positioned(
                    left: arrowOffset,
                    top: 0,
                    bottom: 0,
                    child: _BannerArrowButton(
                      icon: Icons.chevron_left_rounded,
                      onTap: () => _goToPage(
                        (_currentIndex - 1 + _banners.length) %
                            _banners.length,
                      ),
                    ),
                  ),
                  Positioned(
                    right: arrowOffset,
                    top: 0,
                    bottom: 0,
                    child: _BannerArrowButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: () => _goToPage(_currentIndex + 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _banners.length,
                (index) {
                  final active = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: active ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.primary
                          : const Color(0xFFFFCDD8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HomeBannerCard extends StatelessWidget {
  final HomeBannerItem banner;
  final double height;
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback onTap;

  const _HomeBannerCard({
    required this.banner,
    required this.height,
    required this.isDesktop,
    required this.isTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = isDesktop ? 34.0 : 28.0;
    final horizontalPadding = isDesktop ? 64.0 : (isTablet ? 46.0 : 34.0);
    final titleSize = isDesktop ? 38.0 : (isTablet ? 30.0 : 20.0);
    final subtitleSize = isDesktop ? 16.0 : (isTablet ? 14.0 : 11.0);
    final buttonHeight = isDesktop ? 46.0 : (isTablet ? 42.0 : 36.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: Colors.white.withValues(alpha: .76),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: .13),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .035),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: banner.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: _BannerBackground(
                        imagePath: banner.imagePath,
                        categoryName: banner.categoryName,
                        alignment: banner.imageAlignment,
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: .96),
                              Colors.white.withValues(alpha: .78),
                              Colors.white.withValues(alpha: .28),
                              Colors.transparent,
                            ],
                            stops: const [0, .35, .62, 1],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(.78, -.35),
                            radius: 1.18,
                            colors: [
                              Colors.white.withValues(alpha: .34),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        22,
                        isDesktop ? 44 : 34,
                        22,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isDesktop ? 520 : (isTablet ? 390 : 230),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                banner.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: titleSize,
                                  height: 1.02,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.text,
                                  shadows: [
                                    Shadow(
                                      color:
                                          Colors.white.withValues(alpha: .72),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: isDesktop ? 13 : 8),
                              Text(
                                banner.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.text.withValues(alpha: .68),
                                  fontSize: subtitleSize,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                              SizedBox(height: isDesktop ? 22 : 13),
                              _BannerCtaButton(
                                text: banner.buttonText,
                                height: buttonHeight,
                              ),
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
      ),
    );
  }
}

class _BannerBackground extends StatelessWidget {
  final String imagePath;
  final String categoryName;
  final Alignment alignment;

  const _BannerBackground({
    required this.imagePath,
    required this.categoryName,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedImagePath = _normalizeImagePath(imagePath);

    return Image.asset(
      normalizedImagePath,
      fit: BoxFit.cover,
      alignment: alignment,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFE4EA),
              Color(0xFFFFF7F9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              categoryName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _normalizeImagePath(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('assets/assets/')) {
      return trimmed.replaceFirst('assets/assets/', 'assets/');
    }
    return trimmed;
  }
}

class _BannerCtaButton extends StatelessWidget {
  final String text;
  final double height;

  const _BannerCtaButton({
    required this.text,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      constraints: const BoxConstraints(minWidth: 128, maxWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: .28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12.5,
        ),
      ),
    );
  }
}

class _BannerArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _BannerArrowButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: .94),
        shape: const CircleBorder(),
        elevation: 5,
        shadowColor: AppTheme.primary.withValues(alpha: .18),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, color: AppTheme.primary, size: 26),
          ),
        ),
      ),
    );
  }
}
