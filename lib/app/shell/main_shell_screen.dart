import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/bottom_nav_bar.dart';
import '../../features/cart/presentation/controllers/cart_controller.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/products/presentation/controllers/product_list_controller.dart';
import '../../features/products/presentation/screens/product_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import 'main_shell_controller.dart';

/// Root navigation shell hosting Home, Cart, Checkout, and Profile
/// behind the floating curved wave bottom navigation bar.
class MainShellScreen extends GetView<MainShellController> {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final productListController = Get.find<ProductListController>();

    final pages = [
      const ProductListScreen(isEmbeddedInShell: true),
      CartScreen(
        isEmbeddedInShell: true,
        onBrowseProducts: () => controller.selectTab(0),
        onProceedToCheckout: () => controller.selectTab(2),
      ),
      CheckoutScreen(
        isEmbeddedInShell: true,
        onBackToShop: () => controller.selectTab(0),
      ),
      const ProfileScreen(isEmbeddedInShell: true),
    ];

    return Scaffold(
      extendBody: true,
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
      ),
      bottomNavigationBar: Obx(
        () => BottomNavBar(
          currentIndex: controller.currentIndex.value,
          cartCount: cartController.totalItemCount,
          onTabSelected: controller.selectTab,
          onSearchTap: () {
            controller.selectTab(0);
            productListController.focusSearch();
          },
        ),
      ),
    );
  }
}
