import 'package:get/get.dart';
import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/shell/main_shell_screen.dart';
import 'package:shopora/features/cart/presentation/screens/cart_screen.dart';
import 'package:shopora/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:shopora/features/checkout/presentation/screens/order_success_screen.dart';
import 'package:shopora/features/products/presentation/bindings/product_detail_binding.dart';
import 'package:shopora/features/products/presentation/screens/product_detail_screen.dart';
import 'package:shopora/features/splash/presentation/screens/splash_screen.dart';

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage<void>(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage<void>(
      name: AppRoutes.home,
      page: () => const MainShellScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 320),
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
