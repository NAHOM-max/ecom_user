import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class AddToCart {
  final CartRepository repository;

  AddToCart(this.repository);

  Future<void> call(CartItem item) async {
    final existingItems = await repository.getCartItems();
    final existingIndex = existingItems.indexWhere(
      (cartItem) => cartItem.product.id == item.product.id,
    );

    if (existingIndex != -1) {
      final existingItem = existingItems[existingIndex];
      final newQuantity = existingItem.quantity + item.quantity;
      await repository.updateQuantity(item.product.id, newQuantity);
    } else {
      await repository.addToCart(item);
    }
  }
}