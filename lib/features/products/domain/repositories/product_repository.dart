import 'package:shopora/features/products/domain/entities/category.dart';
import 'package:shopora/features/products/domain/entities/paginated_products.dart';
import 'package:shopora/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<PaginatedProducts> getProducts({
    required int limit,
    required int skip,
  });

  Future<PaginatedProducts> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<List<ProductCategory>> getCategories();

  Future<PaginatedProducts> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  });

  Future<Product> getProductById(int id);
}
