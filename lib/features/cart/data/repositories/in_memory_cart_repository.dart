import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';

/// In-memory cart repository used during Stage 1 before SharedPreferences integration in Stage 3.
class InMemoryCartRepository implements CartRepository {
  List<CartItem> _items = const [];

  @override
  Future<List<CartItem>> loadCart() async => List<CartItem>.from(_items);

  @override
  Future<void> saveCart(List<CartItem> items) async {
    _items = List<CartItem>.from(items);
  }

  @override
  Future<void> clearCart() async {
    _items = const [];
  }
}
