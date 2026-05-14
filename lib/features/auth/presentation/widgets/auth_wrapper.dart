import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';

class AuthWrapper extends ConsumerWidget {
  final Widget authenticatedChild;
  final Widget guestChild;

  const AuthWrapper({
    super.key,
    required this.authenticatedChild,
    required this.guestChild,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    switch (authState.status) {
      case AuthStatus.loading:
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      case AuthStatus.authenticated:
        return authenticatedChild;
      case AuthStatus.guest:
        return guestChild;
    }
  }
}