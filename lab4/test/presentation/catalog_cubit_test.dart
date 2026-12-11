import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/domain/usecases/get_catalog.dart';
import 'package:gemstore/presentation/cubits/catalog/catalog_cubit.dart';
import 'package:gemstore/presentation/cubits/catalog/catalog_filters.dart';
import 'package:gemstore/presentation/cubits/catalog/catalog_state.dart';

import '../helpers.dart';

void main() {
  group('CatalogCubit', () {
    late CatalogCubit cubit;

    setUp(() {
      cubit = CatalogCubit(
        GetCatalog(workingRepository()),
        searchDebounce: Duration.zero,
      );
    });

    tearDown(() => cubit.close());

    test('Loading -> Success with the default category', () async {
      final states = <CatalogStatus>[];
      final sub = cubit.stream.listen((s) => states.add(s.status));
      await cubit.load();
      await sub.cancel();

      expect(states.first, CatalogStatus.loading);
      expect(cubit.state.status, CatalogStatus.success);
      expect(cubit.state.filters.categoryId, 'women');
      expect(cubit.state.visibleProducts, hasLength(8));
    });

    test('a category without products gives Empty', () async {
      await cubit.load();
      cubit.selectCategory('men');
      expect(cubit.state.status, CatalogStatus.empty);
    });

    test('filters by price and sorts', () async {
      await cubit.load();
      cubit.setPriceRange(PriceRange.under40);
      cubit.setSort(SortOption.priceLowHigh);
      expect(cubit.state.visibleProducts.map((p) => p.price),
          [29.0, 30.0, 39.99, 39.99]);
    });

    test('searches by name', () async {
      await cubit.load();
      cubit.search('hoodie');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.visibleProducts, hasLength(2));
    });

    test('Error when the API is unreachable', () async {
      final failing = CatalogCubit(GetCatalog(failingRepository()));
      await failing.load();
      expect(failing.state.status, CatalogStatus.error);
      expect(failing.state.errorMessage, 'No internet connection.');
      await failing.close();
    });
  });
}
