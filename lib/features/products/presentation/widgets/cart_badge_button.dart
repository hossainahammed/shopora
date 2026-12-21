import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/theme/app_colors.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';

class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({
    super.key,
    this.onPressed,
  });

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartController = Get.find<CartController>();

    return Obx(() {
      final count = cartController.totalItemCount;
      return Padding(
        padding: const EdgeInsets.only(left: 2, right: 8),
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Open Cart',
            onPressed: onPressed ?? () => Get.toNamed(AppRoutes.cart),
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_bag_outlined, size: 21),
                Positioned(
                  right: -7,
                  top: -6,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                      child: child,
                    ),
                    child: count > 0
                        ? Container(
                            key: ValueKey<int>(count),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4.5,
                              vertical: 1.5,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 17,
                              minHeight: 17,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey<int>(0)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
