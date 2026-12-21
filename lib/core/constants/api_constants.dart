class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  static const String productsEndpoint = '/products';
  static const String searchProductsEndpoint = '/products/search';
  static const String categoriesEndpoint = '/products/categories';
  static const String categoryProductsEndpoint = '/products/category';

  static const Duration requestTimeout = Duration(seconds: 15);
}
