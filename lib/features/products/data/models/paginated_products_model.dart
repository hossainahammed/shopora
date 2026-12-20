import '../../domain/entities/paginated_products.dart';
import 'product_model.dart';

/// Data model for paginated product API responses.
class PaginatedProductsModel extends PaginatedProducts {
  const PaginatedProductsModel({
    required super.products,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory PaginatedProductsModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    final products = rawProducts is List
        ? rawProducts
            .whereType<Map<String, dynamic>>()
            .map(ProductModel.fromJson)
            .toList()
        : <ProductModel>[];

    return PaginatedProductsModel(
      products: products,
      total: (json['total'] as num?)?.toInt() ?? products.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? products.length,
    );
  }
}
