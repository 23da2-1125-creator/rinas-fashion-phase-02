import 'package:flutter/material.dart';

class AppResponsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isMobile(BuildContext context) => width(context) < 650;
  static bool isTablet(BuildContext context) => width(context) >= 650 && width(context) < 1024;
  static bool isDesktop(BuildContext context) => width(context) >= 1024;

  static int gridCount(BuildContext context, {int mobile = 2, int tablet = 3, int desktop = 4}) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  static double pageMaxWidth(BuildContext context) {
    final w = width(context);
    if (w >= 1400) return 1280;
    if (w >= 1024) return 1100;
    if (w >= 800) return 760;
    return w;
  }
}

class ResponsivePage extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const ResponsivePage({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 16)});

  @override
  Widget build(BuildContext context) {
    final maxWidth = AppResponsive.pageMaxWidth(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
