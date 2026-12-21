import 'package:get/get.dart';

import 'package:shopora/core/constants/app_constants.dart';
import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/cart/domain/entities/cart_item.dart';
import 'package:shopora/features/cart/domain/repositories/cart_repository.dart';

class CartController extends GetxController {
  CartController({required CartRepository repository})
      : _repository = repository;

  final CartRepository _repository;

  final RxList<CartItem> items = <CartItem>[].obs;
  final RxBool isLoading = false.obs;

  int get totalItemCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal {
    final total = items.fold<double>(0.0, (sum, item) => sum + item.lineTotal);
    return double.parse(total.toStringAsFixed(2));
  }

  double get deliveryCharge =>
      items.isEmpty ? 0.0 : AppConstants.deliveryCharge;

  double get grandTotal =>
      double.parse((subtotal + deliveryCharge).toStringAsFixed(2));

  bool get isEmpty => items.isEmpty;

  @override
  void onInit() {
    super.onInit();
    loadCart();
  }

  Future<void> loadCart() async {
    isLoading.value = true;
    try {
      final stored = await _repository.loadCart();
      items.assignAll(stored);
    } finally {
      isLoading.value = false;
    }
  }

  int quantityForProduct(int productId) {
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return 0;
    return items[index].quantity;
  }

  Future<void> addToCart(Product product) async {
    final index = items.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      final current = items[index];
      items[index] = current.copyWith(quantity: current.quantity + 1);
    } else {
      items.add(CartItem(product: product, quantity: 1));
    }
    await _persist();
  }

  Future<void> incrementQuantity(int productId) async {
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;

    final current = items[index];
    items[index] = current.copyWith(quantity: current.quantity + 1);
    await _persist();
  }

  Future<void> decrementQuantity(int productId) async {
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;

    final current = items[index];
    if (current.quantity > 1) {
      items[index] = current.copyWith(quantity: current.quantity - 1);
    } else {
      items.removeAt(index);
    }
    await _persist();
  }

  Future<void> removeFromCart(int productId) async {
    items.removeWhere((item) => item.product.id == productId);
    await _persist();
  }

  Future<void> clearCart() async {
    items.clear();
    await _repository.clearCart();
  }

  Future<void> _persist() async {
    await _repository.saveCart(items.toList(growable: false));
  }
}
