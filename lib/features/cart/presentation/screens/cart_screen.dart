import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/theme/app_colors.dart';
import 'package:shopora/core/utils/app_notifier.dart';
import 'package:shopora/core/widgets/app_state_views.dart';
import 'package:shopora/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:shopora/features/cart/presentation/widgets/cart_summary_bar.dart';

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
    final favoritesController = Get.find<FavoritesController>();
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
                  return Obx(() {
                    final isFav =
                        favoritesController.isFavorite(item.product.id);
                    return CartItemTile(
                      item: item,
                      isFavorite: isFav,
                      onToggleFavorite: () async {
                        final added = await favoritesController
                            .toggleFavorite(item.product);
                        AppNotifier.showTopSnackBar(
                          message: added
                              ? '${item.product.title} saved to favourites'
                              : '${item.product.title} removed from favourites',
                          icon: added
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          iconColor: added ? AppColors.accent : null,
                        );
                      },
                      onIncrement: () =>
                          controller.incrementQuantity(item.product.id),
                      onDecrement: () =>
                          controller.decrementQuantity(item.product.id),
                      onRemove: () =>
                          controller.removeFromCart(item.product.id),
                    );
                  });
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
