import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/theme/app_colors.dart';
import 'package:shopora/core/utils/app_notifier.dart';
import 'package:shopora/core/utils/currency_formatter.dart';
import 'package:shopora/core/widgets/app_state_views.dart';
import 'package:shopora/core/widgets/shimmer_placeholders.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/entities/product_review.dart';
import 'package:shopora/features/products/presentation/controllers/product_detail_controller.dart';
import 'package:shopora/features/products/presentation/widgets/cart_badge_button.dart';
import 'package:shopora/features/products/presentation/widgets/product_image_gallery.dart';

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
          return const ProductDetailShimmer();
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

    final stockText = product.availabilityStatus != null
        ? '${product.availabilityStatus!} (${product.stock})'
        : !product.isInStock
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
        if (product.warrantyInformation != null ||
            product.shippingInformation != null ||
            product.returnPolicy != null) ...[
          const SizedBox(height: 22),
          Text(
            'Shipping & Warranty',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _ProductHighlightsCard(product: product),
        ],
        if (product.reviews.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Customer Reviews (${product.reviews.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 17,
                    color: AppColors.ratingStar,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...product.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReviewCard(review: review),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProductHighlightsCard extends StatelessWidget {
  const _ProductHighlightsCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    void addRow(IconData icon, String title, String value) {
      if (rows.isNotEmpty) {
        rows.add(const Divider(height: 1, indent: 46));
      }
      rows.add(_HighlightRow(icon: icon, title: title, value: value));
    }

    if (product.shippingInformation != null) {
      addRow(
        Icons.local_shipping_outlined,
        'Shipping',
        product.shippingInformation!,
      );
    }
    if (product.warrantyInformation != null) {
      addRow(
        Icons.verified_user_outlined,
        'Warranty',
        product.warrantyInformation!,
      );
    }
    if (product.returnPolicy != null) {
      addRow(
        Icons.assignment_return_outlined,
        'Returns',
        product.returnPolicy!,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(children: rows),
      ),
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ProductReview review;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateText = _formatDate(review.date);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor:
                      theme.colorScheme.primary.withValues(alpha: 0.14),
                  child: Text(
                    _initials(review.reviewerName),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.reviewerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (dateText.isNotEmpty)
                        Text(
                          dateText,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < review.rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 15,
                      color: AppColors.ratingStar,
                    );
                  }),
                ),
              ],
            ),
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                review.comment,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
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
                          AppNotifier.showTopSnackBar(
                            message: '${product.title} added to cart',
                            icon: Icons.shopping_bag_outlined,
                            actionLabel: 'View Cart',
                            onAction: () => Get.toNamed(AppRoutes.cart),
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
