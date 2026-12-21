import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../domain/entities/product.dart';
import '../controllers/product_detail_controller.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_image_gallery.dart';

/// Displays swipeable gallery, brand, stock, rating, discounted/original price,
/// full description, and Add to Cart action.
class ProductDetailScreen extends GetView<ProductDetailController> {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: const [
          CartBadgeButton(),
          SizedBox(width: 4),
        ],
      ),
      body: Obx(() {
        final product = controller.product.value;

        if (controller.isLoading.value && product == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.isNoInternet.value && product == null) {
          return AppStateView.noInternet(
            message: controller.errorMessage.value ??
                'Unable to reach server. Please check your connection.',
            onRetry: controller.fetchProductDetails,
          );
        }

        if (controller.errorMessage.value != null && product == null) {
          return AppStateView.error(
            message: controller.errorMessage.value!,
            onRetry: controller.fetchProductDetails,
          );
        }

        if (product == null) {
          return AppStateView.empty(
            title: 'Product unavailable',
            message: 'We could not find details for this product.',
          );
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(
                      () => ProductImageGallery(
                        productId: product.id,
                        images: product.galleryImages,
                        pageController: controller.pageController,
                        currentIndex: controller.currentImageIndex.value,
                        onPageChanged: controller.onPageChanged,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: _ProductInfoSection(product: product),
                    ),
                  ],
                ),
              ),
            ),
            _BottomAddToCartBar(
              product: product,
              cartController: cartController,
            ),
          ],
        );
      }),
    );
  }
}

class _ProductInfoSection extends StatelessWidget {
  const _ProductInfoSection({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stockColor = !product.isInStock
        ? AppColors.error
        : product.stock <= 10
            ? AppColors.warning
            : AppColors.success;

    final stockText = !product.isInStock
        ? 'Out of stock'
        : product.stock <= 10
            ? 'Only ${product.stock} left'
            : 'In stock (${product.stock})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (product.brand != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  product.brand!,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: stockColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 14, color: stockColor),
                  const SizedBox(width: 5),
                  Text(
                    stockText,
                    style: TextStyle(
                      color: stockColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: AppColors.ratingStar,
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              product.rating.toStringAsFixed(2),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              ' / 5.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Flexible(
              child: Text(
                product.category.replaceAll('-', ' ').capitalizeFirst ??
                    product.category,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                CurrencyFormatter.format(product.discountedPrice),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              if (product.hasDiscount) ...[
                Text(
                  CurrencyFormatter.format(product.price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${product.discountPercentage.toStringAsFixed(1)}% OFF',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class _BottomAddToCartBar extends StatelessWidget {
  const _BottomAddToCartBar({
    required this.product,
    required this.cartController,
  });

  final Product product;
  final CartController cartController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final qtyInCart = cartController.quantityForProduct(product.id);
          return Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: product.isInStock
                      ? () async {
                          await cartController.addToCart(product);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('${product.title} added to cart'),
                                duration: const Duration(seconds: 2),
                                action: SnackBarAction(
                                  label: 'View Cart',
                                  onPressed: () => Get.toNamed(AppRoutes.cart),
                                ),
                              ),
                            );
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: Text(
                    !product.isInStock
                        ? 'Out of Stock'
                        : qtyInCart > 0
                            ? 'Add Another ($qtyInCart in cart)'
                            : 'Add to Cart',
                  ),
                ),
              ),
              if (qtyInCart > 0) ...[
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () => Get.toNamed(AppRoutes.cart),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Cart'),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}
