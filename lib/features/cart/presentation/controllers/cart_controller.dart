import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/usecases/add_to_cart.dart';
import '../../domain/usecases/get_cart.dart';
import '../../domain/usecases/remove_from_cart.dart';
import '../../domain/usecases/clear_cart.dart';
import '../../data/datasources/cart_local_datasource.dart';
import '../../data/repositories/cart_repository_impl.dart';

// Data Source Provider
final cartLocalDataSourceProvider = Provider<CartLocalDataSource>((ref) {
  return CartLocalDataSource();
});

// Repository Provider
final cartRepositoryProvider = Provider<CartRepositoryImpl>((ref) {
  return CartRepositoryImpl(
    localDataSource: ref.watch(cartLocalDataSourceProvider),
  );
});

// Use Case Providers
final addToCartUseCaseProvider = Provider<AddToCart>((ref) {
  return AddToCart(ref.watch(cartRepositoryProvider));
});

final getCartUseCaseProvider = Provider<GetCart>((ref) {
  return GetCart(ref.watch(cartRepositoryProvider));
});

final removeFromCartUseCaseProvider = Provider<RemoveFromCart>((ref) {
  return RemoveFromCart(ref.watch(cartRepositoryProvider));
});

final clearCartUseCaseProvider = Provider<ClearCart>((ref) {
  return ClearCart(ref.watch(cartRepositoryProvider));
});

// Cart State
class CartState {
  final List<CartItem> items;
  final bool isLoading;
  final String? error;

  const CartState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  double get totalPrice => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    List<CartItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Cart Notifier
class CartNotifier extends StateNotifier<CartState> {
  final AddToCart _addToCart;
  final GetCart _getCart;
  final RemoveFromCart _removeFromCart;
  final ClearCart _clearCart;

  CartNotifier({
    required AddToCart addToCart,
    required GetCart getCart,
    required RemoveFromCart removeFromCart,
    required ClearCart clearCart,
  })  : _addToCart = addToCart,
        _getCart = getCart,
        _removeFromCart = removeFromCart,
        _clearCart = clearCart,
        super(const CartState()) {
    loadCart();
  }

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _getCart.call();
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addToCart(CartItem item) async {
    try {
      await _addToCart.call(item);
      await loadCart(); // Reload to get updated state
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> removeFromCart(String productId) async {
    try {
      await _removeFromCart.call(productId);
      await loadCart(); // Reload to get updated state
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> clearCart() async {
    try {
      await _clearCart.call();
      state = state.copyWith(items: [], error: null);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    try {
      final repository = _addToCart.repository;
      await repository.updateQuantity(productId, quantity);
      await loadCart(); // Reload to get updated state
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// Cart Provider
final cartNotifierProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(
    addToCart: ref.watch(addToCartUseCaseProvider),
    getCart: ref.watch(getCartUseCaseProvider),
    removeFromCart: ref.watch(removeFromCartUseCaseProvider),
    clearCart: ref.watch(clearCartUseCaseProvider),
  );
});