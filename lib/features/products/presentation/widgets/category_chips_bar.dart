import 'package:flutter/material.dart';

import 'package:shopora/core/utils/app_notifier.dart';
import 'package:shopora/core/widgets/app_cached_image.dart';
import 'package:shopora/features/products/domain/entities/category.dart';

class CategoryChipsBar extends StatelessWidget {
  const CategoryChipsBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<ProductCategory> categories;
  final ProductCategory selectedCategory;
  final ValueChanged<ProductCategory> onSelected;

  static const Map<String, String> _categoryImages = {
    'beauty':
        'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/thumbnail.webp',
    'fragrances':
        'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/thumbnail.webp',
    'furniture':
        'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-chair/thumbnail.webp',
    'groceries':
        'https://cdn.dummyjson.com/product-images/groceries/apple/thumbnail.webp',
    'home-decoration':
        'https://cdn.dummyjson.com/product-images/home-decoration/decoration-swing/thumbnail.webp',
    'kitchen-accessories':
        'https://cdn.dummyjson.com/product-images/kitchen-accessories/bamboo-spatula/thumbnail.webp',
    'laptops':
        'https://cdn.dummyjson.com/product-images/laptops/apple-macbook-pro-14-inch-space-grey/thumbnail.webp',
    'mens-shirts':
        'https://cdn.dummyjson.com/product-images/mens-shirts/blue-&-black-check-shirt/thumbnail.webp',
    'mens-shoes':
        'https://cdn.dummyjson.com/product-images/mens-shoes/nike-air-jordan-1-red-and-black/thumbnail.webp',
    'mens-watches':
        'https://cdn.dummyjson.com/product-images/mens-watches/brown-leather-belt-watch/thumbnail.webp',
    'mobile-accessories':
        'https://cdn.dummyjson.com/product-images/mobile-accessories/apple-airpods/thumbnail.webp',
    'motorcycle':
        'https://cdn.dummyjson.com/product-images/motorcycle/generic-motorcycle/thumbnail.webp',
    'skin-care':
        'https://cdn.dummyjson.com/product-images/skin-care/attitude-super-leaves-hand-soap/thumbnail.webp',
    'smartphones':
        'https://cdn.dummyjson.com/product-images/smartphones/iphone-13-pro/thumbnail.webp',
    'sports-accessories':
        'https://cdn.dummyjson.com/product-images/sports-accessories/american-football/thumbnail.webp',
    'sunglasses':
        'https://cdn.dummyjson.com/product-images/sunglasses/black-sun-glasses/thumbnail.webp',
    'tablets':
        'https://cdn.dummyjson.com/product-images/tablets/ipad-mini-2021-starlight/thumbnail.webp',
    'tops':
        'https://cdn.dummyjson.com/product-images/tops/blue-frock/thumbnail.webp',
    'vehicle':
        'https://cdn.dummyjson.com/product-images/vehicle/300-touring/thumbnail.webp',
    'womens-bags':
        'https://cdn.dummyjson.com/product-images/womens-bags/blue-women\'s-handbag/thumbnail.webp',
    'womens-dresses':
        'https://cdn.dummyjson.com/product-images/womens-dresses/black-women\'s-gown/thumbnail.webp',
    'womens-jewellery':
        'https://cdn.dummyjson.com/product-images/womens-jewellery/green-crystal-earring/thumbnail.webp',
    'womens-shoes':
        'https://cdn.dummyjson.com/product-images/womens-shoes/black-&-brown-slipper/thumbnail.webp',
    'womens-watches':
        'https://cdn.dummyjson.com/product-images/womens-watches/iwc-ingenieur-automatic-steel/thumbnail.webp',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shop by Categories',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              TextButton(
                onPressed: () => _showAllCategoriesSheet(context),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'See all',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category == selectedCategory;

              return _CategoryCircleItem(
                category: category,
                imageUrl: _categoryImages[category.slug],
                isSelected: isSelected,
                onTap: () => onSelected(category),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showAllCategoriesSheet(BuildContext context) {
    final theme = Theme.of(context);

    AppNotifier.showTopSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Categories',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (_, index) {
                    final category = categories[index];
                    return _CategoryCircleItem(
                      category: category,
                      imageUrl: _categoryImages[category.slug],
                      isSelected: category == selectedCategory,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        onSelected(category);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryCircleItem extends StatelessWidget {
  const _CategoryCircleItem({
    required this.category,
    required this.imageUrl,
    required this.isSelected,
    required this.onTap,
  });

  final ProductCategory category;
  final String? imageUrl;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ringColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.75);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 52,
              height: 52,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor,
                  width: isSelected ? 1.8 : 1.2,
                ),
              ),
              child: ClipOval(
                child: category.isAll || imageUrl == null
                    ? Container(
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.14)
                            : theme.colorScheme.surfaceContainerHighest,
                        child: Icon(
                          category.isAll
                              ? Icons.apps_rounded
                              : Icons.category_outlined,
                          size: 20,
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    : Container(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.5),
                        child: AppCachedImage(
                          imageUrl: imageUrl!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
