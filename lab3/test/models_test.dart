import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/data/models/store_data.dart';

import 'helpers.dart';

void main() {
  group('StoreData.fromJson', () {
    late StoreData data;

    setUp(() => data = loadRealStoreData());

    test('parses the home page', () {
      expect(data.home.storeName, 'GemStore');
      expect(data.home.categories, hasLength(4));
      expect(data.home.featureProducts, hasLength(3));
      expect(data.home.recommended, hasLength(2));
      expect(data.home.heroBanner?.slides, 3);
    });

    test('builds a catalog with unique products', () {
      expect(data.catalog, hasLength(8));
      expect(data.catalog.map((p) => p.id).toSet(), hasLength(8));
    });

    test('parses the product page', () {
      final page = data.productPage!;
      expect(page.product.id, 'p003');
      expect(page.colors, hasLength(3));
      expect(page.isSizeAvailable('L'), isTrue);
      expect(page.isSizeAvailable('S'), isFalse);
      expect(page.reviews, hasLength(2));
      expect(page.isFavorite, isTrue);
    });

    test('throws FormatException when homePage is missing', () {
      expect(() => StoreData.fromJson({}), throwsFormatException);
    });
  });
}
