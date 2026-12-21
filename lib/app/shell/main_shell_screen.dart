import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/core/widgets/bottom_nav_bar.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/cart/presentation/screens/cart_screen.dart';
import 'package:shopora/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:shopora/features/products/presentation/controllers/product_list_controller.dart';
import 'package:shopora/features/products/presentation/screens/product_list_screen.dart';
import 'package:shopora/features/profile/presentation/screens/profile_screen.dart';
import 'package:shopora/app/shell/main_shell_controller.dart';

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
