import 'package:get/get.dart';

import '../../features/products/presentation/bindings/product_detail_binding.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/product_list_screen.dart';
import 'app_routes.dart';

/// GetX route definitions connecting named routes to feature screens.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.home,
      page: () => const ProductListScreen(),
    ),
    GetPage<void>(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
      binding: ProductDetailBinding(),
    ),
  ];
}
