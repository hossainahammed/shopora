import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopora/app.dart';
import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/core/error/exceptions.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/products/domain/entities/category.dart';
import 'package:shopora/features/products/domain/entities/paginated_products.dart';
import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/repositories/product_repository.dart';

class _FakeProductRepository implements ProductRepository {
  _FakeProductRepository({this.failOnceWithNoInternet = false});

  bool failOnceWithNoInternet;

  static const sampleProduct = Product(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description: 'Volumizing mascara',
    category: 'beauty',
    price: 20.0,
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
  Future<Product> getProductById(int id) async => sampleProduct;

  @override
  Future<PaginatedProducts> getProducts({
    required int limit,
    required int skip,
  }) async {
    if (failOnceWithNoInternet) {
      failOnceWithNoInternet = false;
      throw const NoInternetException();
    }
    return const PaginatedProducts(
      products: [sampleProduct],
      total: 1,
      skip: 0,
      limit: 10,
    );
  }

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
  });

  tearDown(Get.reset);

  testWidgets('Splash screen shows Shopora centered and navigates to Home',
      (WidgetTester tester) async {
    Get.put<ProductRepository>(_FakeProductRepository(), permanent: true);

    await tester.pumpWidget(const ShoporaApp());
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Shopora'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Hi, Hossain'), findsOneWidget);
  });

  testWidgets('Home screen renders greeting, search bar, categories, and items',
      (WidgetTester tester) async {
    Get.put<ProductRepository>(_FakeProductRepository(), permanent: true);

    await tester.pumpWidget(const ShoporaApp(initialRoute: AppRoutes.home));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Hi, Hossain'), findsOneWidget);
    expect(find.text('Search products...'), findsOneWidget);
    expect(find.text('Shop by Categories'), findsOneWidget);
    expect(find.text('Latest arrivals'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Essence Mascara Lash Princess'), findsAtLeastNWidgets(1));
  });

  testWidgets('Cart and Checkout flow computes totals, \$5 delivery, and places order',
      (WidgetTester tester) async {
    Get.put<ProductRepository>(_FakeProductRepository(), permanent: true);

    await tester.pumpWidget(const ShoporaApp(initialRoute: AppRoutes.home));
    await tester.pump(const Duration(milliseconds: 200));

    final cartController = Get.find<CartController>();
    await cartController.addToCart(_FakeProductRepository.sampleProduct);
    await tester.pump();

    await tester.tap(find.byTooltip('Open Cart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Shopping Cart'), findsOneWidget);
    expect(find.text('\$18.00'), findsAtLeastNWidgets(1));
    expect(find.text('\$5.00'), findsOneWidget);
    expect(find.text('\$23.00'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();

    expect(find.text('\$36.00'), findsAtLeastNWidgets(1));
    expect(find.text('\$41.00'), findsOneWidget);

    await tester.tap(find.text('Proceed to Checkout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Checkout Summary'), findsOneWidget);
    expect(find.text('Delivery Charge (Fixed)'), findsOneWidget);

    await tester.tap(find.text('Place Order'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Order Placed!'), findsOneWidget);
    expect(cartController.isEmpty, isTrue);
  });

  testWidgets('Home displays no-internet state with working Retry button',
      (WidgetTester tester) async {
    Get.put<ProductRepository>(
      _FakeProductRepository(failOnceWithNoInternet: true),
      permanent: true,
    );

    await tester.pumpWidget(const ShoporaApp(initialRoute: AppRoutes.home));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry'));
    await tester.pump();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Essence Mascara Lash Princess'), findsAtLeastNWidgets(1));
  });
}
