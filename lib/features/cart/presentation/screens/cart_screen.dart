import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../controllers/cart_controller.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary_bar.dart';

/// Displays cart items with quantity +/- buttons, remove action, line totals, and grand total.
class CartScreen extends GetView<CartController> {
  const CartScreen({
    super.key,
    this.isEmbeddedInShell = false,
    this.onBrowseProducts,
    this.onProceedToCheckout,
  });

  final bool isEmbeddedInShell;
  final VoidCallback? onBrowseProducts;
  final VoidCallback? onProceedToCheckout;

  @override
  Widget build(BuildContext context) {
    final bottomClearance = isEmbeddedInShell ? 104.0 : 0.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isEmbeddedInShell,
        title: const Text('Shopping Cart'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(bottom: bottomClearance),
            child: AppStateView.empty(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message:
                  'Browse products and add your favorite items to get started.',
              actionLabel: 'Browse Products',
              onAction: onBrowseProducts ?? () => Get.back(),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = controller.items[index];
                  return CartItemTile(
                    item: item,
                    onIncrement: () =>
                        controller.incrementQuantity(item.product.id),
                    onDecrement: () =>
                        controller.decrementQuantity(item.product.id),
                    onRemove: () =>
                        controller.removeFromCart(item.product.id),
                  );
                },
              ),
            ),
            CartSummaryBar(
              itemCount: controller.totalItemCount,
              subtotal: controller.subtotal,
              deliveryCharge: controller.deliveryCharge,
              grandTotal: controller.grandTotal,
              extraBottomPadding: bottomClearance,
              onCheckout:
                  onProceedToCheckout ?? () => Get.toNamed(AppRoutes.checkout),
            ),
          ],
        );
      }),
    );
  }
}
