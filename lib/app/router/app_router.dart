import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/shop/presentation/shop_screen.dart';
import '../../features/shop/presentation/pages/product_detail_page.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/cart/presentation/pages/checkout_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/auth_gate.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

final routerProvider = Provider<GoRouter>((ref) {
  int redirectCount = 0;
  const maxRedirects = 3;
  
  return GoRouter(
    initialLocation: '/shop',
    redirect: (context, state) {
      // Prevent infinite redirect loops
      if (redirectCount >= maxRedirects) {
        redirectCount = 0;
        return null;
      }
      
      final authState = ref.read(authControllerProvider);
      final isAuthRoute = state.matchedLocation.startsWith('/login') || 
                         state.matchedLocation.startsWith('/signup');
      
      // Don't redirect while loading
      if (authState.status == AuthStatus.loading) {
        return null;
      }
      
      // If user is authenticated and trying to access auth routes, redirect to shop
      if (authState.status == AuthStatus.authenticated && isAuthRoute) {
        redirectCount++;
        return '/shop';
      }
      
      redirectCount = 0;
      return null; // No redirect needed
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return LoginPage(redirectPath: redirect);
        },
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) {
          final redirect = state.uri.queryParameters['redirect'];
          return SignupPage(redirectPath: redirect);
        },
      ),
      
      // Main app with auth gate
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AuthGate(
            currentPath: state.matchedLocation,
            child: MainNavigationScreen(navigationShell: navigationShell),
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => const ShopScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      
      // Other routes with auth gate
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          final productId = state.pathParameters['id']!;
          return AuthGate(
            currentPath: state.matchedLocation,
            child: ProductDetailPage(productId: productId),
          );
        },
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => AuthGate(
          currentPath: state.matchedLocation,
          child: const CheckoutPage(),
        ),
      ),
    ],
  );
});

class MainNavigationScreen extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationScreen({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          // Check if trying to access protected routes as guest
          if (authState.status == AuthStatus.guest && (index == 1 || index == 2)) {
            // Redirect to login for Orders (1) or Transactions (2)
            final routes = ['/shop', '/orders', '/transactions', '/profile'];
            context.go('/login?redirect=${routes[index]}');
            return;
          }
          navigationShell.goBranch(index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Transactions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}