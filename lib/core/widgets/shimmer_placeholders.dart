import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({
    super.key,
    required this.childAspectRatio,
    this.itemCount = 6,
    this.bottomPadding = 16,
  });

  final double childAspectRatio;
  final int itemCount;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? const Color(0xFF18221F) : const Color(0xFFEFE7DC);
    final highlightColor =
        isDark ? const Color(0xFF25342F) : const Color(0xFFFAF6F0);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 4, 16, bottomPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (_, _) => Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child: Container(color: baseColor),
              ),
              Expanded(
                flex: 9,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ShimmerBox(width: double.infinity, height: 13),
                      SizedBox(height: 6),
                      _ShimmerBox(width: 96, height: 13),
                      Spacer(),
                      _ShimmerBox(width: 52, height: 11),
                      SizedBox(height: 6),
                      _ShimmerBox(width: 74, height: 15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryChipsShimmer extends StatelessWidget {
  const CategoryChipsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? const Color(0xFF18221F) : const Color(0xFFEFE7DC);
    final highlightColor =
        isDark ? const Color(0xFF25342F) : const Color(0xFFFAF6F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ShimmerBox(width: 140, height: 16),
                _ShimmerBox(width: 46, height: 13),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 80,
          child: Shimmer.fromColors(
            baseColor: baseColor,
            highlightColor: highlightColor,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, _) => const SizedBox(
                width: 64,
                child: Column(
                  children: [
                    _ShimmerBox(width: 52, height: 52, radius: 26),
                    SizedBox(height: 6),
                    _ShimmerBox(width: 44, height: 10, radius: 6),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ProductDetailShimmer extends StatelessWidget {
  const ProductDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        isDark ? const Color(0xFF18221F) : const Color(0xFFEFE7DC);
    final highlightColor =
        isDark ? const Color(0xFF25342F) : const Color(0xFFFAF6F0);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 290,
              width: double.infinity,
              color: baseColor,
            ),
            const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _ShimmerBox(width: 82, height: 24, radius: 8),
                      SizedBox(width: 10),
                      _ShimmerBox(width: 100, height: 24, radius: 8),
                    ],
                  ),
                  SizedBox(height: 14),
                  _ShimmerBox(width: double.infinity, height: 24),
                  SizedBox(height: 8),
                  _ShimmerBox(width: 190, height: 22),
                  SizedBox(height: 16),
                  _ShimmerBox(width: double.infinity, height: 64, radius: 14),
                  SizedBox(height: 20),
                  _ShimmerBox(width: 110, height: 18),
                  SizedBox(height: 10),
                  _ShimmerBox(width: double.infinity, height: 14),
                  SizedBox(height: 8),
                  _ShimmerBox(width: double.infinity, height: 14),
                  SizedBox(height: 8),
                  _ShimmerBox(width: 220, height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.radius = 6,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
