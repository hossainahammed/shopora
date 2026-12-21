import 'package:flutter_test/flutter_test.dart';
import 'package:shopora/features/products/data/models/category_model.dart';
import 'package:shopora/features/products/data/models/paginated_products_model.dart';
import 'package:shopora/features/products/data/models/product_model.dart';

void main() {
  group('ProductModel parsing & pricing', () {
    test('parses full DummyJSON product payload and calculates discounted price',
        () {
      final json = <String, dynamic>{
        'id': 1,
        'title': 'Essence Mascara Lash Princess',
        'description': 'Volumizing mascara for everyday wear.',
        'category': 'beauty',
        'price': 100.0,
        'discountPercentage': 15.5,
        'rating': 4.94,
        'stock': 24,
        'brand': 'Essence',
        'thumbnail': 'https://cdn.dummyjson.com/thumb.webp',
        'images': [
          'https://cdn.dummyjson.com/1.webp',
          'https://cdn.dummyjson.com/2.webp',
        ],
        'warrantyInformation': '3 year warranty',
        'shippingInformation': 'Ships overnight',
        'availabilityStatus': 'In Stock',
        'returnPolicy': '30 days return policy',
        'reviews': [
          {
            'rating': 4,
            'comment': 'Highly impressed!',
            'date': '2025-04-30T09:41:02.053Z',
            'reviewerName': 'Ruby Andrews',
            'reviewerEmail': 'ruby.andrews@x.dummyjson.com',
          },
          {
            'rating': 5,
            'comment': 'Awesome product!',
            'date': '2025-04-30T09:41:02.053Z',
            'reviewerName': 'Leah Henderson',
            'reviewerEmail': 'leah.henderson@x.dummyjson.com',
          },
        ],
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.brand, 'Essence');
      expect(product.price, 100.0);
      expect(product.discountPercentage, 15.5);
      expect(product.hasDiscount, isTrue);
      expect(product.discountedPrice, 84.5);
      expect(product.rating, 4.94);
      expect(product.stock, 24);
      expect(product.isInStock, isTrue);
      expect(product.galleryImages.length, 2);
      expect(product.warrantyInformation, '3 year warranty');
      expect(product.shippingInformation, 'Ships overnight');
      expect(product.availabilityStatus, 'In Stock');
      expect(product.returnPolicy, '30 days return policy');
      expect(product.reviews.length, 2);
      expect(product.reviews.first.reviewerName, 'Ruby Andrews');
      expect(product.reviews.first.comment, 'Highly impressed!');
      expect(product.reviews.first.rating, 4);
    });

    test('handles missing brand, zero discount, and empty images list safely',
        () {
      final json = <String, dynamic>{
        'id': 10,
        'title': 'Fresh Apple',
        'description': 'Crisp orchard apple.',
        'category': 'groceries',
        'price': 2.5,
        'discountPercentage': 0,
        'rating': 4.2,
        'stock': 0,
        'thumbnail': 'https://cdn.dummyjson.com/apple.webp',
        'images': <dynamic>[],
      };

      final product = ProductModel.fromJson(json);

      expect(product.brand, isNull);
      expect(product.hasDiscount, isFalse);
      expect(product.discountedPrice, 2.5);
      expect(product.isInStock, isFalse);
      expect(product.galleryImages, ['https://cdn.dummyjson.com/apple.webp']);
    });
  });

  group('CategoryModel & PaginatedProductsModel parsing', () {
    test('parses category from object map and raw slug string', () {
      final fromObject = CategoryModel.fromDynamic(<String, dynamic>{
        'slug': 'mens-watches',
        'name': 'Mens Watches',
        'url': 'https://dummyjson.com/products/category/mens-watches',
      });
      final fromString = CategoryModel.fromDynamic('skin-care');

      expect(fromObject.slug, 'mens-watches');
      expect(fromObject.name, 'Mens Watches');
      expect(fromString.slug, 'skin-care');
      expect(fromString.name, 'Skin Care');
    });

    test('parses paginated response and determines hasMore accurately', () {
      final page1 = PaginatedProductsModel.fromJson(<String, dynamic>{
        'products': [
          {'id': 1, 'title': 'Item 1', 'price': 10.0},
          {'id': 2, 'title': 'Item 2', 'price': 20.0},
        ],
        'total': 12,
        'skip': 0,
        'limit': 2,
      });

      final lastPage = PaginatedProductsModel.fromJson(<String, dynamic>{
        'products': [
          {'id': 11, 'title': 'Item 11', 'price': 15.0},
          {'id': 12, 'title': 'Item 12', 'price': 25.0},
        ],
        'total': 12,
        'skip': 10,
        'limit': 2,
      });

      expect(page1.products.length, 2);
      expect(page1.hasMore, isTrue);
      expect(lastPage.hasMore, isFalse);
    });
  });
}
