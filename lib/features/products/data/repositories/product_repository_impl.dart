import '../../domain/entities/category.dart';
import '../../domain/entities/paginated_products.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({required ProductRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<PaginatedProducts> getProducts({
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.getProducts(limit: limit, skip: skip);
  }

  @override
  Future<PaginatedProducts> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
    );
  }

  @override
  Future<List<ProductCategory>> getCategories() {
    return _remoteDataSource.getCategories();
  }

  @override
  Future<PaginatedProducts> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  }) {
    return _remoteDataSource.getProductsByCategory(
      categorySlug: categorySlug,
      limit: limit,
      skip: skip,
    );
  }

  @override
  Future<Product> getProductById(int id) {
    return _remoteDataSource.getProductById(id);
  }
}
