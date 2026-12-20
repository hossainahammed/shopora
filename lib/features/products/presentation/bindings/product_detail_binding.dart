import 'package:get/get.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../controllers/product_detail_controller.dart';

/// GetX route binding that provides [ProductDetailController] per detail page.
class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    final Product? initialProduct = args is Product ? args : null;
    final int? productId = args is int ? args : initialProduct?.id;

    Get.lazyPut<ProductDetailController>(
      () => ProductDetailController(
        repository: Get.find<ProductRepository>(),
        initialProduct: initialProduct,
        productId: productId,
      ),
    );
  }
}
