import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/cart_controller.dart';
import 'cart_sheet.dart';

class CartBadge extends ConsumerWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartNotifierProvider);

    return IconButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const CartSheet(),
        );
      },
      icon: Badge(
        isLabelVisible: cartState.totalQuantity > 0,
        label: Text(cartState.totalQuantity.toString()),
        child: const Icon(Icons.shopping_cart),
      ),
    );
  }
}