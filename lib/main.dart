import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'models/product_model.dart';
import 'models/order_model.dart';
import 'models/user_model.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'screens/address_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/coupons_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/notification_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/order_details_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/payment_methods_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/product_listing_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/support_info_screen.dart';
import 'screens/wishlist_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const RinasFashionApp());
}

class RinasFashionApp extends StatefulWidget {
  const RinasFashionApp({super.key});

  @override
  State<RinasFashionApp> createState() => _RinasFashionAppState();
}

class _RinasFashionAppState extends State<RinasFashionApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
      ],
      child: StreamBuilder<User?>(
        stream: AuthService.instance.authStateChanges(),
        builder: (context, snapshot) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (snapshot.hasData) {
              context.read<CartProvider>().syncCart(snapshot.data!.uid);
              context.read<WishlistProvider>().syncWishlist(snapshot.data!.uid);
            } else {
              context.read<CartProvider>().stopCartSync();
              context.read<CartProvider>().clear();
              context.read<WishlistProvider>().stopWishlistSync();
              context.read<WishlistProvider>().clear();
            }
          });

          Widget home = const SplashScreen();

          return MaterialApp(
            title: 'Rinas Fashion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            scrollBehavior: const AppScrollBehavior(),
            home: home,
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case AppRoutes.splash:
                  return MaterialPageRoute(
                      builder: (_) => const SplashScreen());
                case AppRoutes.onboarding:
                  return MaterialPageRoute(
                      builder: (_) => const OnboardingScreen());
                case AppRoutes.login:
                  return MaterialPageRoute(builder: (_) => const LoginScreen());
                case AppRoutes.register:
                  return MaterialPageRoute(
                      builder: (_) => const RegisterScreen());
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
                          product: settings.arguments as ProductModel));
                case AppRoutes.cart:
                  return MaterialPageRoute(builder: (_) => const CartScreen());
                case AppRoutes.checkout:
                  return MaterialPageRoute(
                      builder: (_) => const CheckoutScreen());
                case AppRoutes.success:
                  return MaterialPageRoute(
                      builder: (_) => const OrderSuccessScreen());
                case AppRoutes.search:
                  return MaterialPageRoute(
                      builder: (_) => const SearchScreen());
                case AppRoutes.wishlist:
                  return MaterialPageRoute(
                      builder: (_) => const WishlistScreen());
                case AppRoutes.profile:
                  return MaterialPageRoute(
                      builder: (_) => const ProfileScreen());
                case AppRoutes.notifications:
                  return MaterialPageRoute(
                      builder: (_) => const NotificationScreen());
                case AppRoutes.editProfile:
                  return MaterialPageRoute(
                      builder: (_) => EditProfileScreen(
                          user: settings.arguments as AppUser?));
                case AppRoutes.addresses:
                  return MaterialPageRoute(
                      builder: (_) => const AddressScreen());
                case AppRoutes.orders:
                  return MaterialPageRoute(
                      builder: (_) => OrdersScreen(
                          status: settings.arguments as String? ?? 'All'));
                case AppRoutes.orderDetails:
                  return MaterialPageRoute(
                      builder: (_) => OrderDetailsScreen(
                          order: settings.arguments as OrderModel));
                case AppRoutes.payments:
                  return MaterialPageRoute(
                      builder: (_) => const PaymentMethodsScreen());
                case AppRoutes.coupons:
                  return MaterialPageRoute(
                      builder: (_) => const CouponsScreen());
                case AppRoutes.supportInfo:
                  return MaterialPageRoute(
                      builder: (_) => SupportInfoScreen(
                          title: settings.arguments as String? ?? 'Support'));
                default:
                  return MaterialPageRoute(builder: (_) => const HomeScreen());
              }
            },
          );
        },
      ),
    );
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}
