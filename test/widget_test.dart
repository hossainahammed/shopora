import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopora/app.dart';
import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/features/products/domain/entities/category.dart';
import 'package:shopora/features/products/domain/entities/paginated_products.dart';
import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/repositories/product_repository.dart';

class _FakeProductRepository implements ProductRepository {
  static const _sampleProduct = Product(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description: 'Volumizing mascara',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 10.0,
    rating: 4.94,
    stock: 25,
    brand: 'Essence',
    thumbnail: '',
    images: [],
  );

  @override
  Future<List<ProductCategory>> getCategories() async => const [
        ProductCategory(slug: 'beauty', name: 'Beauty'),
      ];

  @override
  Future<Product> getProductById(int id) async => _sampleProduct;

  @override
  Future<PaginatedProducts> getProducts({
    required int limit,
    required int skip,
  }) async =>
      const PaginatedProducts(
        products: [_sampleProduct],
        total: 1,
        skip: 0,
        limit: 10,
      );

  @override
  Future<PaginatedProducts> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  }) async =>
      getProducts(limit: limit, skip: skip);

  @override
  Future<PaginatedProducts> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async =>
      getProducts(limit: limit, skip: skip);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.put<ProductRepository>(_FakeProductRepository(), permanent: true);
  });

  tearDown(Get.reset);

  testWidgets('Splash screen shows Shopora centered and navigates to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoporaApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Shopora'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Hi, Hossain'), findsOneWidget);
  });

  testWidgets('Home screen renders profile greeting, search bar, and categories',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoporaApp(initialRoute: AppRoutes.home));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Hi, Hossain'), findsOneWidget);
    expect(find.text('Search products...'), findsOneWidget);
    expect(find.text('Shop by Categories'), findsOneWidget);
    expect(find.text('Latest arrivals'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Essence Mascara Lash Princess'), findsAtLeastNWidgets(1));
  });
}
