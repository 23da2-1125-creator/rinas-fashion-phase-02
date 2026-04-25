import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'models/product.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/product_listing_screen.dart';
import 'screens/register_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/wishlist_screen.dart';

void main() {
  runApp(const RinasFashionApp());
}

class RinasFashionApp extends StatelessWidget {
  const RinasFashionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: MaterialApp(
        title: 'Rinas Fashion',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case AppRoutes.splash:
              return MaterialPageRoute(builder: (_) => const SplashScreen());
            case AppRoutes.onboarding:
              return MaterialPageRoute(
                  builder: (_) => const OnboardingScreen());
            case AppRoutes.login:
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case AppRoutes.register:
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case AppRoutes.main:
              return MaterialPageRoute(builder: (_) => const MainShell());
            case AppRoutes.products:
              final category = settings.arguments as String?;
              return MaterialPageRoute(
                  builder: (_) =>
                      ProductListingScreen(initialCategory: category));
            case AppRoutes.productDetails:
              return MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                      product: settings.arguments as Product));
            case AppRoutes.cart:
              return MaterialPageRoute(builder: (_) => const CartScreen());
            case AppRoutes.checkout:
              return MaterialPageRoute(builder: (_) => const CheckoutScreen());
            case AppRoutes.success:
              return MaterialPageRoute(
                  builder: (_) => const OrderSuccessScreen());
            case AppRoutes.search:
              return MaterialPageRoute(builder: (_) => const SearchScreen());
            case AppRoutes.wishlist:
              return MaterialPageRoute(builder: (_) => const WishlistScreen());
          }
          return MaterialPageRoute(builder: (_) => const HomeScreen());
        },
      ),
    );
  }
}
