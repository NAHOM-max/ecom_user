import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _localDataSource;

  CartRepositoryImpl({required CartLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<List<CartItem>> getCartItems() async {
    final items = await _localDataSource.getCartItems();
    return items.cast<CartItem>();
  }

  @override
  Future<void> addToCart(CartItem item) async {
    final items = await _localDataSource.getCartItems();
    items.add(CartItemModel.fromEntity(item));
    await _localDataSource.saveCartItems(items);
  }

  @override
  Future<void> removeFromCart(String productId) async {
    final items = await _localDataSource.getCartItems();
    items.removeWhere((item) => item.product.id == productId);
    await _localDataSource.saveCartItems(items);
  }

  @override
  Future<void> clearCart() async {
    await _localDataSource.clearCart();
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    final items = await _localDataSource.getCartItems();
    final index = items.indexWhere((item) => item.product.id == productId);
    
    if (index != -1) {
      if (quantity <= 0) {
        items.removeAt(index);
      } else {
        items[index] = CartItemModel(
          product: items[index].product,
          quantity: quantity,
        );
      }
      await _localDataSource.saveCartItems(items);
    }
  }
}