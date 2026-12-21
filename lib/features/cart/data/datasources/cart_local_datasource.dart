import 'dart:convert';

import 'package:shopora/core/storage/local_storage_service.dart';
import 'package:shopora/features/cart/data/models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCachedCart();
  Future<void> cacheCart(List<CartItemModel> items);
  Future<void> clearCachedCart();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  CartLocalDataSourceImpl({LocalStorageService? storage}) : _storage = storage;

  LocalStorageService? _storage;

  Future<LocalStorageService> _resolveStorage() async {
    final existing = _storage;
    if (existing != null) return existing;
    final initialized = await LocalStorageService.init();
    _storage = initialized;
    return initialized;
  }

  @override
  Future<List<CartItemModel>> getCachedCart() async {
    try {
      final storage = await _resolveStorage();
      final rawJson = storage.getString(LocalStorageService.cartItemsKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return const [];
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItemModel.fromJson)
          .where((item) => item.product.id > 0 && item.quantity > 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> cacheCart(List<CartItemModel> items) async {
    final storage = await _resolveStorage();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await storage.setString(LocalStorageService.cartItemsKey, encoded);
  }

  @override
  Future<void> clearCachedCart() async {
    final storage = await _resolveStorage();
    await storage.remove(LocalStorageService.cartItemsKey);
  }
}
