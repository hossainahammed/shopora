import 'package:get/get.dart';

import '../../features/cart/data/repositories/in_memory_cart_repository.dart';
import '../../features/cart/domain/repositories/cart_repository.dart';
import '../../features/cart/presentation/controllers/cart_controller.dart';
import '../../features/products/data/repositories/mock_product_repository.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/presentation/controllers/product_list_controller.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';
import '../shell/main_shell_controller.dart';

/// Root GetX dependency injection binding initialized at app startup.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProductRepository>()) {
      Get.put<ProductRepository>(MockProductRepository(), permanent: true);
    }
    if (!Get.isRegistered<CartRepository>()) {
      Get.put<CartRepository>(InMemoryCartRepository(), permanent: true);
    }

    if (!Get.isRegistered<MainShellController>()) {
      Get.put<MainShellController>(MainShellController(), permanent: true);
    }
    if (!Get.isRegistered<ProfileController>()) {
      Get.put<ProfileController>(ProfileController(), permanent: true);
    }
    if (!Get.isRegistered<CartController>()) {
      Get.put<CartController>(
        CartController(repository: Get.find<CartRepository>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ProductListController>()) {
      Get.put<ProductListController>(
        ProductListController(repository: Get.find<ProductRepository>()),
        permanent: true,
      );
    }
  }
}
