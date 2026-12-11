import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/logic/catalog/catalog_cubit.dart';
import 'package:gemstore/logic/catalog/catalog_filters.dart';
import 'package:gemstore/logic/catalog/catalog_state.dart';

import 'helpers.dart';

void main() {
  group('CatalogCubit', () {
    late CatalogCubit cubit;

    setUp(() {
      cubit = CatalogCubit(
        FakeStoreRepository(loadRealStoreData()),
        searchDebounce: Duration.zero,
      );
    });

    tearDown(() => cubit.close());

    test('loads products and selects the default category (Success)', () async {
      await cubit.load();
      expect(cubit.state.status, CatalogStatus.success);
      expect(cubit.state.filters.categoryId, 'women');
      expect(cubit.state.visibleProducts, hasLength(8));
    });

    test('a category without products gives the Empty state', () async {
      await cubit.load();
      cubit.selectCategory('men');
      expect(cubit.state.status, CatalogStatus.empty);
      expect(cubit.state.hasData, isTrue);
    });

    test('filters by price and sorts', () async {
      await cubit.load();
      cubit.selectCategory(null);
      cubit.setPriceRange(PriceRange.under40);
      cubit.setSort(SortOption.priceLowHigh);
      final prices = cubit.state.visibleProducts.map((p) => p.price).toList();
      expect(prices, [29.0, 30.0, 39.99, 39.99]);
    });

    test('searches by name', () async {
      await cubit.load();
      cubit.search('hoodie');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final names = cubit.state.visibleProducts.map((p) => p.name).toList();
      expect(names, containsAll(['White fashion hoodie', 'Rise Crop Hoodie']));
      expect(names, hasLength(2));
    });

    test('resetFilters clears everything', () async {
      await cubit.load();
      cubit.setPriceRange(PriceRange.over60);
      cubit.resetFilters();
      expect(cubit.state.filters, const CatalogFilters());
      expect(cubit.state.visibleProducts, hasLength(8));
    });

    test('emits Error when the repository fails', () async {
      final failing = CatalogCubit(FailingStoreRepository());
      await failing.load();
      expect(failing.state.status, CatalogStatus.error);
      expect(failing.state.errorMessage, 'Test error');
      await failing.close();
    });
  });
}
