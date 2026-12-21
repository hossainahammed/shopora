import 'package:shopora/features/products/domain/entities/product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get unitPrice => product.discountedPrice;

  double get lineTotal =>
      double.parse((unitPrice * quantity).toStringAsFixed(2));

  CartItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
