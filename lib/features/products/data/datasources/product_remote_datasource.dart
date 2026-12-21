import 'package:shopora/core/constants/api_constants.dart';
import 'package:shopora/core/error/exceptions.dart';
import 'package:shopora/core/network/api_client.dart';
import 'package:shopora/features/products/data/models/category_model.dart';
import 'package:shopora/features/products/data/models/paginated_products_model.dart';
import 'package:shopora/features/products/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<PaginatedProductsModel> getProducts({
    required int limit,
    required int skip,
  });

  Future<PaginatedProductsModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<List<CategoryModel>> getCategories();

  Future<PaginatedProductsModel> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  });

  Future<ProductModel> getProductById(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<PaginatedProductsModel> getProducts({
    required int limit,
    required int skip,
  }) async {
    final data = await _apiClient.get(
      ApiConstants.productsEndpoint,
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
      },
    );

    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected product list format.');
    }
    return PaginatedProductsModel.fromJson(data);
  }

  @override
  Future<PaginatedProductsModel> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final data = await _apiClient.get(
      ApiConstants.searchProductsEndpoint,
      queryParameters: {
        'q': query,
        'limit': '$limit',
        'skip': '$skip',
      },
    );

    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected search response format.');
    }
    return PaginatedProductsModel.fromJson(data);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final data = await _apiClient.get(ApiConstants.categoriesEndpoint);

    if (data is! List) {
      throw const ServerException('Unexpected categories format.');
    }
    return data
        .map(CategoryModel.fromDynamic)
        .where((category) => category.slug.isNotEmpty)
        .toList();
  }

  @override
  Future<PaginatedProductsModel> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  }) async {
    final encodedSlug = Uri.encodeComponent(categorySlug);
    final data = await _apiClient.get(
      '${ApiConstants.categoryProductsEndpoint}/$encodedSlug',
      queryParameters: {
        'limit': '$limit',
        'skip': '$skip',
      },
    );

    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected category products format.');
    }
    return PaginatedProductsModel.fromJson(data);
  }

  @override
  Future<ProductModel> getProductById(int id) async {
    final data = await _apiClient.get('${ApiConstants.productsEndpoint}/$id');

    if (data is! Map<String, dynamic>) {
      throw const ServerException('Unexpected product details format.');
    }
    return ProductModel.fromJson(data);
  }
}
