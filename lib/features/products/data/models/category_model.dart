import '../../domain/entities/category.dart';

/// Data model for [ProductCategory] supporting both DummyJSON object and string formats.
class CategoryModel extends ProductCategory {
  const CategoryModel({
    required super.slug,
    required super.name,
  });

  factory CategoryModel.fromDynamic(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final slug = raw['slug']?.toString().trim() ?? '';
      final name = raw['name']?.toString().trim() ?? _formatSlug(slug);
      return CategoryModel(slug: slug, name: name);
    }

    final slug = raw?.toString().trim() ?? '';
    return CategoryModel(slug: slug, name: _formatSlug(slug));
  }

  static String _formatSlug(String slug) {
    if (slug.isEmpty) return 'All';
    return slug
        .split('-')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
