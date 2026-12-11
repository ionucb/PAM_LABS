import 'package:equatable/equatable.dart';

import 'banners.dart';
import 'category.dart';
import 'product.dart';

/// Continutul paginii principale (raspunsul de la GET /feed).
class HomeFeed extends Equatable {
  const HomeFeed({
    required this.storeName,
    required this.categories,
    required this.heroBanner,
    required this.featureProducts,
    required this.newCollection,
    required this.recommended,
    required this.topCollections,
    required this.categoryPromos,
  });

  final String storeName;
  final List<Category> categories;
  final HeroBanner? heroBanner;
  final List<Product> featureProducts;
  final PromoBanner? newCollection;
  final List<Product> recommended;
  final List<PromoBanner> topCollections;
  final List<CategoryPromo> categoryPromos;

  bool get hasProducts => featureProducts.isNotEmpty || recommended.isNotEmpty;

  /// Categoria marcata ca selectata (sau prima, daca niciuna nu e marcata).
  String? get defaultCategoryId {
    for (final category in categories) {
      if (category.isSelected) return category.id;
    }
    return categories.isEmpty ? null : categories.first.id;
  }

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
