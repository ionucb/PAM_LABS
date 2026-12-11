import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_catalog.dart';
import 'catalog_filters.dart';
import 'catalog_state.dart';

/// Gestioneaza lista de produse: incarcare, cautare, filtrare si sortare.
class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(
    this._getCatalog, {
    this.searchDebounce = const Duration(milliseconds: 300),
  }) : super(const CatalogState());

  final GetCatalog _getCatalog;
  final Duration searchDebounce;

  Timer? _debounce;
  bool _initialCategoryApplied = false;

  Future<void> load({bool forceRefresh = false}) async {
    emit(state.copyWith(status: CatalogStatus.loading));
    final result = await _getCatalog(forceRefresh: forceRefresh);
    if (isClosed) return;

    switch (result) {
      case Ok(value: final catalog):
        var filters = state.filters;
        // La prima incarcare folosim categoria selectata implicit de server.
        if (!_initialCategoryApplied) {
          _initialCategoryApplied = true;
          final initial = catalog.initialCategoryId;
          if (initial != null) filters = filters.copyWith(categoryId: initial);
        }
        _emitFiltered(
          all: catalog.products,
          categories: catalog.categories,
          filters: filters,
        );
      case Err(:final failure):
        emit(state.copyWith(
          status: CatalogStatus.error,
          errorMessage: failure.message,
        ));
    }
  }

  /// Cautarea este "debounced": filtrarea porneste dupa ce utilizatorul
  /// se opreste din scris.
  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      if (!isClosed) _updateFilters(state.filters.copyWith(query: query.trim()));
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    _updateFilters(state.filters.copyWith(query: ''));
  }

  void selectCategory(String? categoryId) =>
      _updateFilters(state.filters.copyWith(categoryId: categoryId));

  void setPriceRange(PriceRange range) =>
      _updateFilters(state.filters.copyWith(priceRange: range));

  void setSort(SortOption sort) =>
      _updateFilters(state.filters.copyWith(sort: sort));

  void applySheetFilters({
    required PriceRange priceRange,
    required SortOption sort,
  }) {
    _updateFilters(state.filters.copyWith(priceRange: priceRange, sort: sort));
  }

  void resetFilters() {
    _debounce?.cancel();
    _updateFilters(const CatalogFilters());
  }

  void _updateFilters(CatalogFilters filters) {
    final canFilter = state.status == CatalogStatus.success ||
        state.status == CatalogStatus.empty;
    if (!canFilter) {
      // Datele nu sunt inca disponibile: doar memoram filtrele.
      emit(state.copyWith(filters: filters, errorMessage: state.errorMessage));
      return;
    }
    _emitFiltered(
      all: state.allProducts,
      categories: state.categories,
      filters: filters,
    );
  }

  void _emitFiltered({
    required List<Product> all,
    required List<Category> categories,
    required CatalogFilters filters,
  }) {
    final visible = applyCatalogFilters(all, filters);
    emit(CatalogState(
      status: visible.isEmpty ? CatalogStatus.empty : CatalogStatus.success,
      allProducts: all,
      visibleProducts: visible,
      categories: categories,
      filters: filters,
    ));
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
