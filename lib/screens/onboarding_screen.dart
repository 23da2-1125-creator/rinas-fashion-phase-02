import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/demo_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_index == DemoData.onboarding.length - 1) {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: DemoData.onboarding.length,
              onPageChanged: (value) => setState(() => _index = value),
              itemBuilder: (context, index) {
                final item = DemoData.onboarding[index];
                return GestureDetector(
                  onTap: _goNext,
                  child: Container(
                    color: AppTheme.bg,
                    alignment: Alignment.center,
                    child: Image.asset(
                      item.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                );
              },
            ),

            // Invisible tap area over the designed bottom buttons in the artwork.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 170,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _goNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
