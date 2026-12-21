import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/shell/main_shell_controller.dart';
import 'package:shopora/core/widgets/app_state_views.dart';
import 'package:shopora/core/widgets/shimmer_placeholders.dart';
import 'package:shopora/core/widgets/theme_toggle_button.dart';
import 'package:shopora/features/profile/presentation/controllers/profile_controller.dart';
import 'package:shopora/features/products/presentation/controllers/product_list_controller.dart';
import 'package:shopora/features/products/presentation/widgets/cart_badge_button.dart';
import 'package:shopora/features/products/presentation/widgets/category_chips_bar.dart';
import 'package:shopora/features/products/presentation/widgets/featured_promo_card.dart';
import 'package:shopora/features/products/presentation/widgets/latest_arrivals_section.dart';
import 'package:shopora/features/products/presentation/widgets/product_card.dart';
import 'package:shopora/features/products/presentation/widgets/product_search_bar.dart';

class ProductListScreen extends GetView<ProductListController> {
  const ProductListScreen({
    super.key,
    this.isEmbeddedInShell = false,
  });

  final bool isEmbeddedInShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profileController = Get.find<ProfileController>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    const horizontalPadding = 16.0;
    const gridSpacing = 12.0;
    final cardWidth = (screenWidth - (horizontalPadding * 2) - gridSpacing) / 2;
    final cardHeight = (cardWidth * 1.42).clamp(235.0, 290.0);
    final childAspectRatio = cardWidth / cardHeight;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        titleSpacing: 16,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (Get.isRegistered<MainShellController>()) {
              Get.find<MainShellController>().selectTab(3);
            }
          },
          child: Obx(() {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.outlineVariant,
                      width: 1.2,
                    ),
                  ),
                  child: CircleAvatar(
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.14),
                    child: Icon(
                      Icons.person_rounded,
                      size: 22,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hi, ${profileController.firstName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profileController.tagline.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
        actions: const [
          ThemeToggleButton(),
          CartBadgeButton(),
          SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Obx(
              () => ProductSearchBar(
                controller: controller.searchTextController,
                focusNode: controller.searchFocusNode,
                hasQuery: controller.searchQuery.value.isNotEmpty,
                onChanged: controller.onSearchChanged,
                onClear: controller.clearSearch,
              ),
            ),
          ),
          Obx(
            () => controller.isLoadingCategories.value &&
                    controller.categories.length <= 1
                ? const CategoryChipsShimmer()
                : CategoryChipsBar(
                    categories: controller.categories.toList(),
                    selectedCategory: controller.selectedCategory.value,
                    onSelected: controller.selectCategory,
                  ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.products.isEmpty) {
                return ProductGridShimmer(
                  childAspectRatio: childAspectRatio,
                  bottomPadding: isEmbeddedInShell ? 112 : 16,
                );
              }

              if (controller.isNoInternet.value &&
                  controller.products.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refreshProducts,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: isEmbeddedInShell ? 104 : 0,
                          ),
                          child: AppStateView.noInternet(
                            message: controller.errorMessage.value ??
                                'Check your network connection and try again.',
                            onRetry: controller.retry,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.errorMessage.value != null &&
                  controller.products.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refreshProducts,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: isEmbeddedInShell ? 104 : 0,
                          ),
                          child: AppStateView.error(
                            message: controller.errorMessage.value!,
                            onRetry: controller.retry,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (controller.products.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refreshProducts,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.only(
                            bottom: isEmbeddedInShell ? 104 : 0,
                          ),
                          child: AppStateView.empty(
                            title: controller.isSearching
                                ? 'No results for "${controller.searchQuery.value.trim()}"'
                                : 'No products available',
                            message: controller.isSearching
                                ? 'Try a different keyword or clear the search filter.'
                                : 'Pull down to refresh or pick another category.',
                            actionLabel: controller.isSearching
                                ? 'Clear Search'
                                : 'Refresh',
                            onAction: controller.isSearching
                                ? controller.clearSearch
                                : controller.retry,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final showHomeShowcases =
                  !controller.isSearching &&
                  controller.selectedCategory.value.isAll &&
                  controller.featuredProducts.isNotEmpty;

              return RefreshIndicator(
                onRefresh: controller.refreshProducts,
                child: CustomScrollView(
                  controller: controller.scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (showHomeShowcases) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 14),
                          child: FeaturedPromoCard(
                            products: controller.featuredProducts.toList(),
                            onShopNow: (product) => Get.toNamed(
                              AppRoutes.productDetail,
                              arguments: product,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: LatestArrivalsSection(
                            products: controller.latestArrivals.toList(),
                            onProductTap: (product) => Get.toNamed(
                              AppRoutes.productDetail,
                              arguments: product,
                            ),
                            onSeeAll: controller.scrollToCatalog,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                          child: Text(
                            'All Products',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        horizontalPadding,
                        4,
                        horizontalPadding,
                        16,
                      ),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: gridSpacing,
                          mainAxisSpacing: gridSpacing,
                          childAspectRatio: childAspectRatio,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = controller.products[index];
                            return ProductCard(
                              product: product,
                              onTap: () => Get.toNamed(
                                AppRoutes.productDetail,
                                arguments: product,
                              ),
                            );
                          },
                          childCount: controller.products.length,
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: isEmbeddedInShell ? 104 : 0,
                        ),
                        child: _PaginationFooter(
                          isLoadingMore: controller.isLoadingMore.value,
                          loadMoreError: controller.loadMoreError.value,
                          hasMore: controller.hasMore.value,
                          onRetryLoadMore: controller.loadMoreProducts,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoadingMore,
    required this.loadMoreError,
    required this.hasMore,
    required this.onRetryLoadMore,
  });

  final bool isLoadingMore;
  final String? loadMoreError;
  final bool hasMore;
  final VoidCallback onRetryLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          children: [
            Text(
              loadMoreError!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onRetryLoadMore,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry loading more'),
            ),
          ],
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        child: Center(
          child: Text(
            'You have reached the end',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return const SizedBox(height: 20);
  }
}
