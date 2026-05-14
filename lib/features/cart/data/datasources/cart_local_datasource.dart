import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/cart_item_model.dart';

class CartLocalDataSource {
  static const String _cartKey = 'cart_items';
  final FlutterSecureStorage _storage;

  CartLocalDataSource({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<List<CartItemModel>> getCartItems() async {
    try {
      final cartJson = await _storage.read(key: _cartKey);
      if (cartJson == null) return [];

      final List<dynamic> cartList = json.decode(cartJson);
      return cartList.map((item) => CartItemModel.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveCartItems(List<CartItemModel> items) async {
    try {
      final cartJson = json.encode(items.map((item) => item.toJson()).toList());
      await _storage.write(key: _cartKey, value: cartJson);
    } catch (e) {
      throw Exception('Failed to save cart items: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      await _storage.delete(key: _cartKey);
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }
}