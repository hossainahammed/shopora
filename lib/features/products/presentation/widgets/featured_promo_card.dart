import 'package:flutter/material.dart';

import 'package:shopora/app/theme/app_colors.dart';
import 'package:shopora/core/utils/currency_formatter.dart';
import 'package:shopora/core/widgets/animated_tap_scale.dart';
import 'package:shopora/core/widgets/app_cached_image.dart';
import 'package:shopora/features/products/domain/entities/product.dart';

class FeaturedPromoCard extends StatefulWidget {
  const FeaturedPromoCard({
    super.key,
    required this.products,
    required this.onShopNow,
  });

  final List<Product> products;
  final ValueChanged<Product> onShopNow;

  @override
  State<FeaturedPromoCard> createState() => _FeaturedPromoCardState();
}

class _FeaturedPromoCardState extends State<FeaturedPromoCard> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (!_pageController.hasClients || widget.products.isEmpty) return;
    final target = index.clamp(0, widget.products.length - 1);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final safeIndex = _currentIndex.clamp(0, widget.products.length - 1);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 174,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.products.length,
                    onPageChanged: (index) {
                      setState(() => _currentIndex = index);
                    },
                    itemBuilder: (context, index) {
                      final product = widget.products[index];
                      return _PromoBannerSlide(
                        product: product,
                        isDark: isDark,
                        onShopNow: () => widget.onShopNow(product),
                      );
                    },
                  ),
                ),
                if (widget.products.length > 1 && safeIndex > 0)
                  Positioned(
                    left: -10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _CarouselArrowButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: () => _goToPage(safeIndex - 1),
                      ),
                    ),
                  ),
                if (widget.products.length > 1 &&
                    safeIndex < widget.products.length - 1)
                  Positioned(
                    right: -10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _CarouselArrowButton(
                        icon: Icons.chevron_right_rounded,
                        onTap: () => _goToPage(safeIndex + 1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.products.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.products.length, (index) {
              final active = index == safeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                height: 6,
                width: active ? 20 : 6,
                decoration: BoxDecoration(
                  color: active
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _PromoBannerSlide extends StatelessWidget {
  const _PromoBannerSlide({
    required this.product,
    required this.isDark,
    required this.onShopNow,
  });

  final Product product;
  final bool isDark;
  final VoidCallback onShopNow;

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? AppColors.darkTextPrimary : const Color(0xFF231814);
    final buttonBg = isDark ? AppColors.primaryDark : const Color(0xFF231814);
    final buttonTextColor = isDark ? AppColors.darkBackground : Colors.white;

    return GestureDetector(
      onTap: onShopNow,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF16161B), Color(0xFF24242C)]
                : const [Color(0xFFF1E3D3), Color(0xFFE2C9AE)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 16,
              right: 16,
              bottom: -10,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(
                  'STYLE',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: (isDark ? Colors.white : Colors.white)
                        .withValues(alpha: isDark ? 0.08 : 0.48),
                    height: 1,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 14,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: isDark ? 0.45 : 0.8),
              ),
            ),
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 8, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyFormatter.format(product.discountedPrice),
                          style: TextStyle(
                            color: titleColor.withValues(alpha: 0.78),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        AnimatedTapScale(
                          pressedScale: 0.94,
                          child: Material(
                            color: buttonBg,
                            borderRadius: BorderRadius.circular(24),
                            child: InkWell(
                              onTap: onShopNow,
                              borderRadius: BorderRadius.circular(24),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Text(
                                  'Shop now',
                                  style: TextStyle(
                                    color: buttonTextColor,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 14, 10),
                    child: AppCachedImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.contain,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CarouselArrowButton extends StatelessWidget {
  const _CarouselArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: (isDark ? AppColors.darkSurface : Colors.white)
          .withValues(alpha: 0.92),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(
            icon,
            size: 20,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
