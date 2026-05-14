import 'dart:convert';
import '../../domain/entities/cart_item.dart';
import '../../../shop/data/models/product_model.dart';

class CartItemModel extends CartItem {
  const CartItemModel({
    required super.product,
    required super.quantity,
  });

  factory CartItemModel.fromEntity(CartItem entity) {
    return CartItemModel(
      product: entity.product is ProductModel 
          ? entity.product 
          : ProductModel(
              id: entity.product.id,
              name: entity.product.name,
              price: entity.product.price,
              category: entity.product.category,
              group: entity.product.group,
              imagePath: entity.product.imagePath,
            ),
      quantity: entity.quantity,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': (product as ProductModel).toJson(),
      'quantity': quantity,
    };
  }

  String toJsonString() => json.encode(toJson());

  factory CartItemModel.fromJsonString(String jsonString) {
    return CartItemModel.fromJson(json.decode(jsonString));
  }
}