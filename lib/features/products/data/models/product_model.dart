import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/entities/product_review.dart';

class ProductReviewModel extends ProductReview {
  const ProductReviewModel({
    required super.rating,
    required super.comment,
    required super.date,
    required super.reviewerName,
    required super.reviewerEmail,
  });

  factory ProductReviewModel.fromEntity(ProductReview review) {
    return ProductReviewModel(
      rating: review.rating,
      comment: review.comment,
      date: review.date,
      reviewerName: review.reviewerName,
      reviewerEmail: review.reviewerEmail,
    );
  }

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date']?.toString();
    return ProductReviewModel(
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString().trim() ?? '',
      date: rawDate != null ? DateTime.tryParse(rawDate) : null,
      reviewerName: json['reviewerName']?.toString().trim() ?? 'Anonymous',
      reviewerEmail: json['reviewerEmail']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'date': date?.toIso8601String(),
      'reviewerName': reviewerName,
      'reviewerEmail': reviewerEmail,
    };
  }
}

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.thumbnail,
    required super.images,
    super.warrantyInformation,
    super.shippingInformation,
    super.availabilityStatus,
    super.returnPolicy,
    super.reviews = const [],
  });

  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      description: product.description,
      category: product.category,
      price: product.price,
      discountPercentage: product.discountPercentage,
      rating: product.rating,
      stock: product.stock,
      brand: product.brand,
      thumbnail: product.thumbnail,
      images: product.images,
      warrantyInformation: product.warrantyInformation,
      shippingInformation: product.shippingInformation,
      availabilityStatus: product.availabilityStatus,
      returnPolicy: product.returnPolicy,
      reviews: product.reviews,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final parsedImages = rawImages is List
        ? rawImages
            .where((item) => item != null && item.toString().trim().isNotEmpty)
            .map((item) => item.toString())
            .toList()
        : <String>[];

    final rawReviews = json['reviews'];
    final parsedReviews = rawReviews is List
        ? rawReviews
            .whereType<Map<String, dynamic>>()
            .map(ProductReviewModel.fromJson)
            .toList()
        : <ProductReviewModel>[];

    String? readOptional(String key) {
      final value = json[key]?.toString().trim();
      return (value != null && value.isNotEmpty) ? value : null;
    }

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'Untitled Product',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      brand: readOptional('brand'),
      thumbnail: json['thumbnail']?.toString() ?? '',
      images: parsedImages,
      warrantyInformation: readOptional('warrantyInformation'),
      shippingInformation: readOptional('shippingInformation'),
      availabilityStatus: readOptional('availabilityStatus'),
      returnPolicy: readOptional('returnPolicy'),
      reviews: parsedReviews,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'thumbnail': thumbnail,
      'images': images,
      'warrantyInformation': warrantyInformation,
      'shippingInformation': shippingInformation,
      'availabilityStatus': availabilityStatus,
      'returnPolicy': returnPolicy,
      'reviews': reviews
          .map((review) => ProductReviewModel.fromEntity(review).toJson())
          .toList(),
    };
  }
}
