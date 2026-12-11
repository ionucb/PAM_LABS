import 'package:equatable/equatable.dart';

import 'banners.dart';
import 'category.dart';
import 'json_utils.dart';
import 'product.dart';

/// Continutul paginii principale (`homePage` din JSON).
class HomeData extends Equatable {
  const HomeData({
    required this.storeName,
    required this.categories,
    required this.heroBanner,
    required this.featureProducts,
    required this.newCollection,
    required this.recommended,
    required this.topCollections,
    required this.categoryPromos,
  });

  factory HomeData.fromJson(Json json) {
    final categories = readList(json, 'categories', Category.fromJson);
    final defaultCategoryId = defaultCategoryIdOf(categories);
    Product parseProduct(Json item) =>
        Product.fromJson(item, defaultCategoryId: defaultCategoryId);

    final hero = readObject(json, 'heroBanner');
    final newCollection = readObject(json, 'newCollection');

    return HomeData(
      storeName: readString(json, 'storeName', 'GemStore'),
      categories: categories,
      heroBanner: hero == null ? null : HeroBanner.fromJson(hero),
      featureProducts: readList(json, 'featureProducts', parseProduct),
      newCollection:
          newCollection == null ? null : PromoBanner.fromJson(newCollection),
      recommended: readList(json, 'recommended', parseProduct),
      topCollections: readList(json, 'topCollections', PromoBanner.fromJson),
      categoryPromos: readList(json, 'categoryPromos', CategoryPromo.fromJson),
    );
  }

  /// Categoria selectata implicit in JSON (sau prima, daca nu e niciuna).
  static String defaultCategoryIdOf(List<Category> categories) {
    for (final category in categories) {
      if (category.isSelected) return category.id;
    }
    return categories.isEmpty ? 'all' : categories.first.id;
  }

  final String storeName;
  final List<Category> categories;
  final HeroBanner? heroBanner;
  final List<Product> featureProducts;
  final PromoBanner? newCollection;
  final List<Product> recommended;
  final List<PromoBanner> topCollections;
  final List<CategoryPromo> categoryPromos;

  bool get hasProducts => featureProducts.isNotEmpty || recommended.isNotEmpty;

  @override
  List<Object?> get props => [
        storeName,
        categories,
        heroBanner,
        featureProducts,
        newCollection,
        recommended,
        topCollections,
        categoryPromos,
      ];
}
