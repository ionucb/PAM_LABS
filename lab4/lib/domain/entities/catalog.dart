import 'package:equatable/equatable.dart';

import 'category.dart';
import 'product.dart';

/// Catalogul complet folosit de ecranul Discover si de Favorites.
class Catalog extends Equatable {
  const Catalog({
    required this.products,
    required this.categories,
    this.initialCategoryId,
    this.initialFavoriteIds = const {},
  });

  final List<Product> products;
  final List<Category> categories;
  final String? initialCategoryId;
  final Set<String> initialFavoriteIds;

  @override
  List<Object?> get props =>
      [products, categories, initialCategoryId, initialFavoriteIds];
}
