import 'package:equatable/equatable.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/entities/product.dart';
import 'catalog_filters.dart';

enum CatalogStatus { initial, loading, success, empty, error }

class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.allProducts = const [],
    this.visibleProducts = const [],
    this.categories = const [],
    this.filters = const CatalogFilters(),
    this.errorMessage,
  });

  final CatalogStatus status;

  /// Toate produsele incarcate din JSON.
  final List<Product> allProducts;

  /// Produsele ramase dupa cautare, filtrare si sortare.
  final List<Product> visibleProducts;
  final List<Category> categories;
  final CatalogFilters filters;
  final String? errorMessage;

  bool get hasData => allProducts.isNotEmpty;

  bool get isLoading =>
      status == CatalogStatus.initial || status == CatalogStatus.loading;

  CatalogState copyWith({
    CatalogStatus? status,
    List<Product>? allProducts,
    List<Product>? visibleProducts,
    List<Category>? categories,
    CatalogFilters? filters,
    String? errorMessage,
  }) {
    return CatalogState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      visibleProducts: visibleProducts ?? this.visibleProducts,
      categories: categories ?? this.categories,
      filters: filters ?? this.filters,
      // Mesajul de eroare se pastreaza doar daca e transmis explicit.
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, allProducts, visibleProducts, categories, filters, errorMessage];
}
