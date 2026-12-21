import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopora/core/constants/app_constants.dart';
import 'package:shopora/core/storage/local_storage_service.dart';
import 'package:shopora/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:shopora/features/cart/data/models/cart_item_model.dart';
import 'package:shopora/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:shopora/features/cart/domain/entities/cart_item.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/products/domain/entities/product.dart';

void main() {
  const productA = Product(
    id: 1,
    title: 'Leather Watch',
    description: 'Minimalist watch',
    category: 'mens-watches',
    price: 100.0,
    discountPercentage: 20.0,
    rating: 4.8,
    stock: 15,
    brand: 'Chrono',
    thumbnail: '',
    images: [],
  );

  const productB = Product(
    id: 2,
    title: 'Sunglasses',
    description: 'UV400 eyewear',
    category: 'sunglasses',
    price: 25.5,
    discountPercentage: 0.0,
    rating: 4.5,
    stock: 30,
    brand: 'Sol',
    thumbnail: '',
    images: [],
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Cart total & quantity logic', () {
    test('computes line totals, subtotal, fixed \$5 delivery, and grand total',
        () async {
      final storage = await LocalStorageService.init();
      final repository = CartRepositoryImpl(
        localDataSource: CartLocalDataSourceImpl(storage: storage),
      );
      final controller = CartController(repository: repository);

      expect(controller.isEmpty, isTrue);
      expect(controller.deliveryCharge, 0.0);
      expect(controller.grandTotal, 0.0);

      await controller.addToCart(productA);
      await controller.addToCart(productA);
      await controller.addToCart(productB);

      expect(controller.totalItemCount, 3);
      expect(controller.items.length, 2);
      expect(controller.items[0].lineTotal, 160.0);
      expect(controller.items[1].lineTotal, 25.5);
      expect(controller.subtotal, 185.5);
      expect(controller.deliveryCharge, AppConstants.deliveryCharge);
      expect(controller.grandTotal, 190.5);

      await controller.decrementQuantity(productA.id);
      expect(controller.quantityForProduct(productA.id), 1);
      expect(controller.subtotal, 105.5);
      expect(controller.grandTotal, 110.5);

      await controller.decrementQuantity(productB.id);
      expect(controller.quantityForProduct(productB.id), 0);
      expect(controller.items.length, 1);

      await controller.clearCart();
      expect(controller.isEmpty, isTrue);
      expect(controller.deliveryCharge, 0.0);
      expect(controller.grandTotal, 0.0);
    });

    test('persists cart across SharedPreferences restarts', () async {
      final storage1 = await LocalStorageService.init();
      final repo1 = CartRepositoryImpl(
        localDataSource: CartLocalDataSourceImpl(storage: storage1),
      );
      final controller1 = CartController(repository: repo1);
      await controller1.addToCart(productA);
      await controller1.incrementQuantity(productA.id);

      final storage2 = await LocalStorageService.init();
      final repo2 = CartRepositoryImpl(
        localDataSource: CartLocalDataSourceImpl(storage: storage2),
      );
      final controller2 = CartController(repository: repo2);
      await controller2.loadCart();

      expect(controller2.items.length, 1);
      expect(controller2.items.first.product.id, productA.id);
      expect(controller2.items.first.quantity, 2);
      expect(controller2.grandTotal, 165.0);
    });

    test('serializes and deserializes CartItemModel cleanly', () {
      const original = CartItem(product: productA, quantity: 3);
      final json = CartItemModel.fromEntity(original).toJson();
      final restored = CartItemModel.fromJson(json);

      expect(restored.product.id, productA.id);
      expect(restored.product.title, productA.title);
      expect(restored.quantity, 3);
      expect(restored.lineTotal, 240.0);
    });
  });
}
