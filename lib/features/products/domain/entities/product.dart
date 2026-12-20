class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand;
  final String thumbnail;
  final List<String> images;

  bool get hasDiscount => discountPercentage > 0;

  /// Effective price after applying [discountPercentage], rounded to 2 decimals.
  double get discountedPrice {
    if (!hasDiscount) return price;
    final raw = price * (1 - discountPercentage / 100);
    return double.parse(raw.toStringAsFixed(2));
  }

  /// Gallery image list guaranteed to contain at least the thumbnail if available.
  List<String> get galleryImages {
    if (images.isNotEmpty) return images;
    if (thumbnail.isNotEmpty) return [thumbnail];
    return const [];
  }

  bool get isInStock => stock > 0;
}
