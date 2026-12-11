import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/core/error/failures.dart';
import 'package:gemstore/core/result.dart';
import 'package:gemstore/domain/usecases/get_catalog.dart';
import 'package:gemstore/domain/usecases/get_product_details.dart';

import '../helpers.dart';

void main() {
  group('GetCatalog', () {
    test('merges /feed and /feed/details into 8 unique products', () async {
      final catalog = (await GetCatalog(workingRepository())()).valueOrNull!;

      expect(catalog.products, hasLength(8));
      expect(catalog.initialCategoryId, 'women');
      expect(catalog.products.every((p) => p.categoryId == 'women'), isTrue);
      expect(catalog.initialFavoriteIds, {'p003'});
    });

    test('still works when /feed/details fails', () async {
      final repository = workingRepository()
        ..details = const Err(ServerFailure('down', statusCode: 500));

      final catalog = (await GetCatalog(repository)()).valueOrNull!;

      expect(catalog.products, hasLength(5));
    });

    test('returns the failure when /feed fails', () async {
      final result = await GetCatalog(failingRepository())();
      expect((result as Err).failure, isA<NetworkFailure>());
    });
  });

  group('GetProductDetails', () {
    test('returns full details for the featured product', () async {
      final details =
          (await GetProductDetails(workingRepository())('p003')).valueOrNull!;
      expect(details.reviews, isNotEmpty);
    });

    test('builds basic details for other products', () async {
      final details =
          (await GetProductDetails(workingRepository())('p001')).valueOrNull!;
      expect(details.product.name, 'Turtleneck Sweater');
      expect(details.reviews, isEmpty);
      expect(details.similarProducts.map((p) => p.id), isNot(contains('p001')));
    });

    test('returns NotFoundFailure for an unknown id', () async {
      final result = await GetProductDetails(workingRepository())('nope');
      expect((result as Err).failure, isA<NotFoundFailure>());
    });
  });
}
