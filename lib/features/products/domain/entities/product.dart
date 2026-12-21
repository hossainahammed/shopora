import 'package:shopora/features/products/domain/entities/product_review.dart';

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
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    this.returnPolicy,
    this.reviews = const [],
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
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final String? returnPolicy;
  final List<ProductReview> reviews;

  bool get hasDiscount => discountPercentage > 0;

  double get discountedPrice {
    if (!hasDiscount) return price;
    final raw = price * (1 - discountPercentage / 100);
    return double.parse(raw.toStringAsFixed(2));
  }

  List<String> get galleryImages {
    if (images.isNotEmpty) return images;
    if (thumbnail.isNotEmpty) return [thumbnail];
    return const [];
  }

  bool get isInStock => stock > 0;
}
