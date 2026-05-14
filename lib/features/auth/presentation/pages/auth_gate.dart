import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/auth_controller.dart';

class AuthGate extends ConsumerWidget {
  final Widget child;
  final String currentPath;

  const AuthGate({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    // Protected routes that require authentication
    final protectedRoutes = ['/checkout', '/orders', '/transactions'];
    final isProtectedRoute = protectedRoutes.any((route) => currentPath.startsWith(route));

    // Show loading while checking auth status
    if (authState.status == AuthStatus.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (isProtectedRoute && authState.status == AuthStatus.guest) {
      // Redirect to login with return path
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login?redirect=$currentPath');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return child;
  }
}