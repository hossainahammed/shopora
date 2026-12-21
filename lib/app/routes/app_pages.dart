import 'package:get/get.dart';

import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/checkout/presentation/screens/order_success_screen.dart';
import '../../features/products/presentation/bindings/product_detail_binding.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../shell/main_shell_screen.dart';
import 'app_routes.dart';

/// GetX route definitions connecting named routes to feature screens.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.home,
      page: () => const MainShellScreen(),
    ),
    GetPage<void>(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailScreen(),
      binding: ProductDetailBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.cart,
      page: () => const CartScreen(),
    ),
    GetPage<void>(
      name: AppRoutes.checkout,
      page: () => const CheckoutScreen(),
    ),
    GetPage<void>(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
