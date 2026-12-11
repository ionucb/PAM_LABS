import 'package:equatable/equatable.dart';

import '../../../domain/entities/product.dart';

enum SortOption {
  recommended('Recommended'),
  priceLowHigh('Price: low to high'),
  priceHighLow('Price: high to low'),
  nameAZ('Name: A to Z'),
  nameZA('Name: Z to A');

  const SortOption(this.label);

  final String label;
}

enum PriceRange {
  all('All prices', null, null),
  under40(r'Under $40', null, 40.0),
  from40to60(r'$40 – $60', 40.0, 60.0),
  over60(r'Over $60', 60.0, null);

  const PriceRange(this.label, this.min, this.max);

  final String label;
  final double? min;
  final double? max;

  bool matches(double price) {
    final lower = min;
    final upper = max;
    if (lower != null && upper != null) return price >= lower && price <= upper;
    if (lower != null) return price > lower;
    if (upper != null) return price < upper;
    return true;
  }
}

const Object _unset = Object();

/// Criteriile curente de cautare / filtrare / sortare.
class CatalogFilters extends Equatable {
  const CatalogFilters({
    this.query = '',
    this.categoryId,
    this.priceRange = PriceRange.all,
    this.sort = SortOption.recommended,
  });

  final String query;

  /// `null` inseamna "toate categoriile".
  final String? categoryId;
  final PriceRange priceRange;
  final SortOption sort;

  /// Numarul de filtre din bottom sheet care sunt active (pentru badge).
  int get activeSheetFilters =>
      (priceRange != PriceRange.all ? 1 : 0) +
      (sort != SortOption.recommended ? 1 : 0);

  bool get hasAny =>
      query.isNotEmpty || categoryId != null || activeSheetFilters > 0;

  CatalogFilters copyWith({
    String? query,
    Object? categoryId = _unset,
    PriceRange? priceRange,
    SortOption? sort,
  }) {
    return CatalogFilters(
      query: query ?? this.query,
      categoryId:
          identical(categoryId, _unset) ? this.categoryId : categoryId as String?,
      priceRange: priceRange ?? this.priceRange,
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [query, categoryId, priceRange, sort];
}

/// Functie pura (usor de testat) care aplica filtrele pe lista de produse.
List<Product> applyCatalogFilters(List<Product> products, CatalogFilters f) {
  final query = f.query.trim().toLowerCase();

  final result = products.where((product) {
    final matchesQuery =
        query.isEmpty || product.name.toLowerCase().contains(query);
    final matchesCategory =
        f.categoryId == null || product.categoryId == f.categoryId;
    return matchesQuery && matchesCategory && f.priceRange.matches(product.price);
  }).toList();

  switch (f.sort) {
    case SortOption.recommended:
      break;
    case SortOption.priceLowHigh:
      result.sort((a, b) => a.price.compareTo(b.price));
    case SortOption.priceHighLow:
      result.sort((a, b) => b.price.compareTo(a.price));
    case SortOption.nameAZ:
      result.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case SortOption.nameZA:
      result.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
  }
  return result;
}
