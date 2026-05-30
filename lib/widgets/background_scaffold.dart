import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../data/demo_data.dart';

class BackgroundScaffold extends StatelessWidget {
  final Widget child;
  final bool safeArea;
  final EdgeInsetsGeometry contentPadding;

  const BackgroundScaffold({
    super.key,
    required this.child,
    this.safeArea = true,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 18),
  });

  @override
  Widget build(BuildContext context) {
    Widget body = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          DemoData.authBackground,
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        Container(color: Colors.white.withValues(alpha: .06)),
        ResponsivePage(
          padding: contentPadding,
          child: child,
        ),
      ],
    );

    if (safeArea) body = SafeArea(child: body);
    return Scaffold(body: body);
  }
}
