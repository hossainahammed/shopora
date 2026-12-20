import '../../../products/data/models/product_model.dart';
import '../../domain/entities/cart_item.dart';

/// Data model for [CartItem] with JSON serialization for local persistence.
class CartItemModel extends CartItem {
  const CartItemModel({
    required super.product,
    required super.quantity,
  });

  factory CartItemModel.fromEntity(CartItem item) {
    return CartItemModel(
      product: ProductModel.fromEntity(item.product),
      quantity: item.quantity,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'] as Map<String, dynamic>? ?? {};
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    return CartItemModel(
      product: ProductModel.fromJson(productJson),
      quantity: quantity < 1 ? 1 : quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product': ProductModel.fromEntity(product).toJson(),
      'quantity': quantity,
    };
  }
}
