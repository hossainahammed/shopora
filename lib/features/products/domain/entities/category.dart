class ProductCategory {
  const ProductCategory({
    required this.slug,
    required this.name,
  });

  final String slug;
  final String name;

  static const ProductCategory all = ProductCategory(slug: '', name: 'All');

  bool get isAll => slug.isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductCategory &&
          runtimeType == other.runtimeType &&
          slug == other.slug;

  @override
  int get hashCode => slug.hashCode;
}
