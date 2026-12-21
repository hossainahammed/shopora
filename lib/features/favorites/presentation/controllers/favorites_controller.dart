import 'dart:convert';

import 'package:get/get.dart';

import 'package:shopora/core/storage/local_storage_service.dart';
import 'package:shopora/features/products/data/models/product_model.dart';
import 'package:shopora/features/products/domain/entities/product.dart';

class FavoritesController extends GetxController {
  FavoritesController({LocalStorageService? storage}) : _storage = storage;

  LocalStorageService? _storage;

  final RxList<Product> favorites = <Product>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<LocalStorageService> _resolveStorage() async {
    final existing = _storage;
    if (existing != null) return existing;
    final initialized = await LocalStorageService.init();
    _storage = initialized;
    return initialized;
  }

  bool isFavorite(int productId) {
    return favorites.any((item) => item.id == productId);
  }

  Future<void> loadFavorites() async {
    try {
      final storage = await _resolveStorage();
      final raw = storage.getString(LocalStorageService.favoritesKey);
      if (raw == null || raw.trim().isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      favorites.assignAll(
        decoded
            .whereType<Map<String, dynamic>>()
            .map(ProductModel.fromJson)
            .where((item) => item.id > 0)
            .toList(),
      );
    } catch (_) {
      favorites.clear();
    }
  }

  Future<bool> toggleFavorite(Product product) async {
    final index = favorites.indexWhere((item) => item.id == product.id);
    final bool added;
    if (index != -1) {
      favorites.removeAt(index);
      added = false;
    } else {
      favorites.insert(0, product);
      added = true;
    }
    await _persist();
    return added;
  }

  Future<void> removeFavorite(int productId) async {
    favorites.removeWhere((item) => item.id == productId);
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final storage = await _resolveStorage();
      final encoded = jsonEncode(
        favorites
            .map((product) => ProductModel.fromEntity(product).toJson())
            .toList(),
      );
      await storage.setString(LocalStorageService.favoritesKey, encoded);
    } catch (_) {}
  }
}
