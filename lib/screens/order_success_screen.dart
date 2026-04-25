import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/cart_provider.dart';
import '../widgets/app_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .4, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (_, value, child) => Transform.scale(scale: value, child: child),
                child: const CircleAvatar(radius: 62, backgroundColor: AppTheme.primaryLight, child: Icon(Icons.check_circle, size: 82, color: AppTheme.primary)),
              ),
              const SizedBox(height: 30),
              const Text('Order Placed Successfully!', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, fontFamily: 'serif')),
              const SizedBox(height: 12),
              const Text('Thank you for shopping with Rinas Fashion. This is a Phase 1 UI confirmation screen.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, height: 1.5)),
              const SizedBox(height: 32),
              AppButton(text: 'Back to Home', onPressed: () { context.read<CartProvider>().clear(); Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false); }),
            ],
          ),
        ),
      ),
    );
  }
}
