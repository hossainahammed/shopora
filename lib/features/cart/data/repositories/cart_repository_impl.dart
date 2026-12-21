import 'package:shopora/features/cart/domain/entities/cart_item.dart';
import 'package:shopora/features/cart/domain/repositories/cart_repository.dart';
import 'package:shopora/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:shopora/features/cart/data/models/cart_item_model.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl({required CartLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final CartLocalDataSource _localDataSource;

  @override
  Future<List<CartItem>> loadCart() {
    return _localDataSource.getCachedCart();
  }

  @override
  Future<void> saveCart(List<CartItem> items) {
    final models = items.map(CartItemModel.fromEntity).toList(growable: false);
    return _localDataSource.cacheCart(models);
  }

  @override
  Future<void> clearCart() {
    return _localDataSource.clearCachedCart();
  }
}
