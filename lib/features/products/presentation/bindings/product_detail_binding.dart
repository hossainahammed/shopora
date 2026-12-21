import 'package:get/get.dart';

import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/repositories/product_repository.dart';
import 'package:shopora/features/products/presentation/controllers/product_detail_controller.dart';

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
