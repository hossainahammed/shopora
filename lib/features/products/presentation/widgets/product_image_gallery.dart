import 'package:flutter/material.dart';

import '../../../../core/widgets/app_cached_image.dart';

/// Swipeable product image gallery with dot indicators and page counter.
class ProductImageGallery extends StatelessWidget {
  const ProductImageGallery({
    super.key,
    required this.productId,
    required this.images,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final int productId;
  final List<String> images;
  final PageController pageController;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final galleryHeight = (screenHeight * 0.38).clamp(240.0, 360.0);

    return SizedBox(
      height: galleryHeight,
      width: double.infinity,
      child: Stack(
        children: [
          Container(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.35),
            child: images.isEmpty
                ? const AppCachedImage(imageUrl: '', fit: BoxFit.contain)
                : PageView.builder(
                    controller: pageController,
                    itemCount: images.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (context, index) {
                      final imageWidget = AppCachedImage(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                      );
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: index == 0
                            ? Hero(
                                tag: 'product-hero-$productId',
                                child: imageWidget,
                              )
                            : imageWidget,
                      );
                    },
                  ),
          ),
          if (images.length > 1)
            Positioned(
              top: 12,
              right: 14,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${currentIndex + 1} / ${images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  final isActive = index == currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 7,
                    width: isActive ? 22 : 7,
                    decoration: BoxDecoration(
                      color: isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
