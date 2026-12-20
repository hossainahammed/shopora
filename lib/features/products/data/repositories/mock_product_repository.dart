import '../../domain/entities/category.dart';
import '../../domain/entities/paginated_products.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

class MockProductRepository implements ProductRepository {
  static const List<ProductCategory> _categories = [
    ProductCategory(slug: 'beauty', name: 'Beauty'),
    ProductCategory(slug: 'fragrances', name: 'Fragrances'),
    ProductCategory(slug: 'furniture', name: 'Furniture'),
    ProductCategory(slug: 'groceries', name: 'Groceries'),
    ProductCategory(slug: 'smartphones', name: 'Smartphones'),
  ];

  static const List<Product> _products = [
    Product(
      id: 1,
      title: 'Essence Mascara Lash Princess',
      description:
          'Volumizing and lengthening mascara crafted for dramatic lashes with all-day wear.',
      category: 'beauty',
      price: 9.99,
      discountPercentage: 10.48,
      rating: 4.94,
      stock: 99,
      brand: 'Essence',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/beauty/essence-mascara-lash-princess/1.webp',
      ],
    ),
    Product(
      id: 2,
      title: 'Eyeshadow Palette with Mirror',
      description:
          'Versatile everyday and evening shades packed in a sleek travel-friendly mirrored case.',
      category: 'beauty',
      price: 19.99,
      discountPercentage: 18.19,
      rating: 4.28,
      stock: 34,
      brand: 'Glamour Beauty',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/beauty/eyeshadow-palette-with-mirror/1.webp',
      ],
    ),
    Product(
      id: 3,
      title: 'Powder Canister',
      description:
          'Finely milled translucent setting powder that blurs pores and controls shine naturally.',
      category: 'beauty',
      price: 14.99,
      discountPercentage: 9.84,
      rating: 4.64,
      stock: 89,
      brand: 'Velvet Touch',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/beauty/powder-canister/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/beauty/powder-canister/1.webp',
      ],
    ),
    Product(
      id: 4,
      title: 'Red Lipstick',
      description:
          'Rich satin-matte crimson pigment infused with nourishing botanical oils.',
      category: 'beauty',
      price: 12.99,
      discountPercentage: 12.16,
      rating: 4.36,
      stock: 91,
      brand: 'Chic Cosmetics',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/beauty/red-lipstick/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/beauty/red-lipstick/1.webp',
      ],
    ),
    Product(
      id: 5,
      title: 'Calvin Klein CK One',
      description:
          'Classic unisex eau de toilette featuring crisp citrus notes and warm subtle musk.',
      category: 'fragrances',
      price: 49.99,
      discountPercentage: 11.87,
      rating: 4.85,
      stock: 29,
      brand: 'Calvin Klein',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/1.webp',
        'https://cdn.dummyjson.com/product-images/fragrances/calvin-klein-ck-one/2.webp',
      ],
    ),
    Product(
      id: 6,
      title: 'Chanel Coco Noir Eau De',
      description:
          'Sophisticated evening fragrance blending bergamot, rose, and luminous patchouli.',
      category: 'fragrances',
      price: 129.99,
      discountPercentage: 16.51,
      rating: 4.26,
      stock: 58,
      brand: 'Chanel',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/fragrances/chanel-coco-noir-eau-de/1.webp',
      ],
    ),
    Product(
      id: 7,
      title: 'Dior J\'adore',
      description:
          'Iconic floral bouquet crafted from ylang-ylang, Damascus rose, and jasmine.',
      category: 'fragrances',
      price: 89.99,
      discountPercentage: 14.72,
      rating: 4.80,
      stock: 98,
      brand: 'Dior',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/fragrances/dior-j\'adore/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/fragrances/dior-j\'adore/1.webp',
      ],
    ),
    Product(
      id: 8,
      title: 'Annibale Colombo Bed',
      description:
          'Handcrafted hardwood frame with tailored upholstery for elevated bedroom comfort.',
      category: 'furniture',
      price: 1899.99,
      discountPercentage: 8.57,
      rating: 4.77,
      stock: 8,
      brand: 'Annibale Colombo',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/1.webp',
        'https://cdn.dummyjson.com/product-images/furniture/annibale-colombo-bed/2.webp',
      ],
    ),
    Product(
      id: 9,
      title: 'Knoll Saarinen Executive Chair',
      description:
          'Ergonomic sculpted shell lounge and desk chair built for modern workspaces.',
      category: 'furniture',
      price: 499.99,
      discountPercentage: 15.23,
      rating: 4.88,
      stock: 26,
      brand: 'Knoll',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-chair/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/furniture/knoll-saarinen-executive-chair/1.webp',
      ],
    ),
    Product(
      id: 10,
      title: 'Fresh Organic Apples',
      description:
          'Crisp orchard-picked red apples packed with natural sweetness and crunch.',
      category: 'groceries',
      price: 1.99,
      discountPercentage: 0.0,
      rating: 4.19,
      stock: 150,
      brand: null,
      thumbnail:
          'https://cdn.dummyjson.com/product-images/groceries/apple/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/groceries/apple/1.webp',
      ],
    ),
    Product(
      id: 11,
      title: 'iPhone 13 Pro',
      description:
          'ProMotion OLED display, triple-lens camera system, and surgical-grade stainless steel.',
      category: 'smartphones',
      price: 1099.99,
      discountPercentage: 9.37,
      rating: 4.71,
      stock: 56,
      brand: 'Apple',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/smartphones/iphone-13-pro/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/smartphones/iphone-13-pro/1.webp',
      ],
    ),
    Product(
      id: 12,
      title: 'Samsung Galaxy S10',
      description:
          'Infinity-O AMOLED screen with ultra-wide camera performance and sleek glass finish.',
      category: 'smartphones',
      price: 699.99,
      discountPercentage: 12.50,
      rating: 4.52,
      stock: 42,
      brand: 'Samsung',
      thumbnail:
          'https://cdn.dummyjson.com/product-images/smartphones/samsung-galaxy-s10/thumbnail.webp',
      images: [
        'https://cdn.dummyjson.com/product-images/smartphones/samsung-galaxy-s10/1.webp',
      ],
    ),
  ];

  @override
  Future<List<ProductCategory>> getCategories() async => _categories;

  @override
  Future<Product> getProductById(int id) async {
    return _products.firstWhere(
      (product) => product.id == id,
      orElse: () => _products.first,
    );
  }

  @override
  Future<PaginatedProducts> getProducts({
    required int limit,
    required int skip,
  }) async {
    final slice = _products.skip(skip).take(limit).toList();
    return PaginatedProducts(
      products: slice,
      total: _products.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<PaginatedProducts> getProductsByCategory({
    required String categorySlug,
    required int limit,
    required int skip,
  }) async {
    final filtered =
        _products.where((p) => p.category == categorySlug).toList();
    final slice = filtered.skip(skip).take(limit).toList();
    return PaginatedProducts(
      products: slice,
      total: filtered.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<PaginatedProducts> searchProducts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final normalized = query.toLowerCase();
    final filtered = _products
        .where(
          (p) =>
              p.title.toLowerCase().contains(normalized) ||
              p.description.toLowerCase().contains(normalized) ||
              p.category.toLowerCase().contains(normalized),
        )
        .toList();
    final slice = filtered.skip(skip).take(limit).toList();
    return PaginatedProducts(
      products: slice,
      total: filtered.length,
      skip: skip,
      limit: limit,
    );
  }
}
