import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../widgets/order_summary_card.dart';

/// Checkout Summary screen showing subtotal, fixed $5 delivery charge, total,
/// and Place Order button that clears the cart and shows [OrderSuccessScreen].
class CheckoutScreen extends GetView<CartController> {
  const CheckoutScreen({
    super.key,
    this.isEmbeddedInShell = false,
    this.onBackToShop,
  });

  final bool isEmbeddedInShell;
  final VoidCallback? onBackToShop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomClearance = isEmbeddedInShell ? 104.0 : 0.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isEmbeddedInShell,
        title: const Text('Checkout Summary'),
      ),
      body: Obx(() {
        if (controller.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(bottom: bottomClearance),
            child: AppStateView.empty(
              icon: Icons.shopping_cart_outlined,
              title: 'Nothing to check out',
              message: 'Add items to your cart before proceeding to checkout.',
              actionLabel: 'Back to Shop',
              onAction:
                  onBackToShop ?? () => Get.offAllNamed(AppRoutes.home),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  OrderSummaryCard(
                    items: controller.items.toList(),
                    subtotal: controller.subtotal,
                    deliveryCharge: controller.deliveryCharge,
                    total: controller.grandTotal,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Standard Delivery',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Flat \$5.00 delivery charge applied to every order.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 14 + bottomClearance),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                border: Border(top: BorderSide(color: theme.dividerColor)),
              ),
              child: SafeArea(
                top: false,
                bottom: bottomClearance == 0,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final totalPaid = controller.grandTotal;
                      final itemCount = controller.totalItemCount;
                      if (Get.isRegistered<ProfileController>()) {
                        Get.find<ProfileController>().recordOrder(
                          itemCount: itemCount,
                          totalAmount: totalPaid,
                        );
                      }
                      await controller.clearCart();
                      if (isEmbeddedInShell) {
                        Get.toNamed(
                          AppRoutes.orderSuccess,
                          arguments: {
                            'total': totalPaid,
                            'itemCount': itemCount,
                          },
                        );
                      } else {
                        Get.offNamed(
                          AppRoutes.orderSuccess,
                          arguments: {
                            'total': totalPaid,
                            'itemCount': itemCount,
                          },
                        );
                      }
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Place Order'),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
