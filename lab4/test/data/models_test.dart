import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/data/models/home_feed_model.dart';
import 'package:gemstore/data/models/product_details_model.dart';
import 'package:gemstore/data/models/product_model.dart';

import '../helpers.dart';

void main() {
  group('HomeFeedModel', () {
    test('deserializes the /feed response', () {
      final model = HomeFeedModel.fromJson(fixtureJson('feed.json'));

      expect(model.storeName, 'GemStore');
      expect(model.categories, hasLength(4));
      expect(model.featureProducts.first.name, 'Turtleneck Sweater');
      expect(model.featureProducts.first.price, 39.99);
      expect(model.heroBanner?.slides, 3);
    });

    test('toJson -> fromJson gives the same data', () {
      final model = HomeFeedModel.fromJson(fixtureJson('feed.json'));
      final again = HomeFeedModel.fromJson(model.toJson());
      expect(again.toJson(), model.toJson());
      expect(again.toEntity(), model.toEntity());
    });
  });

  group('ProductDetailsModel', () {
    final json = fixtureJson('details.json')['product'] as Map<String, dynamic>;

    test('deserializes the /feed/details response', () {
      final details = ProductDetailsModel.fromJson(json).toEntity();

      expect(details.product.id, 'p003');
      expect(details.colors.map((c) => c.id), ['beige', 'black', 'coral']);
      expect(details.isSizeAvailable('S'), isFalse);
      expect(details.isSizeAvailable('L'), isTrue);
      expect(details.reviews, hasLength(2));
      expect(details.similarProducts, hasLength(3));
      expect(details.isFavorite, isTrue);
    });

    test('toJson -> fromJson gives the same entity', () {
      final model = ProductDetailsModel.fromJson(json);
      expect(ProductDetailsModel.fromJson(model.toJson()).toEntity(),
          model.toEntity());
    });
  });

  test('ProductModel throws FormatException when "id" is missing', () {
    expect(() => ProductModel.fromJson({'name': 'X', 'price': 1}),
        throwsFormatException);
  });
}
