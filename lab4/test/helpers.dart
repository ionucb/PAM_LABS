import 'dart:convert';
import 'dart:io';

import 'package:gemstore/core/error/failures.dart';
import 'package:gemstore/core/result.dart';
import 'package:gemstore/data/models/home_feed_model.dart';
import 'package:gemstore/data/models/product_details_model.dart';
import 'package:gemstore/domain/entities/home_feed.dart';
import 'package:gemstore/domain/entities/product_details.dart';
import 'package:gemstore/domain/repositories/store_repository.dart';

/// Raspunsuri reale salvate de la API (/v1/feed si /v1/feed/details).
String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

Map<String, dynamic> fixtureJson(String name) =>
    jsonDecode(fixture(name)) as Map<String, dynamic>;

HomeFeed sampleFeed() =>
    HomeFeedModel.fromJson(fixtureJson('feed.json')).toEntity();

ProductDetails sampleDetails() => ProductDetailsModel.fromJson(
        fixtureJson('details.json')['product'] as Map<String, dynamic>)
    .toEntity();

class FakeStoreRepository implements StoreRepository {
  FakeStoreRepository({required this.feed, required this.details});

  Result<HomeFeed> feed;
  Result<ProductDetails> details;
  int feedCalls = 0;
  int detailsCalls = 0;

  @override
  Future<Result<HomeFeed>> getHomeFeed({bool forceRefresh = false}) async {
    feedCalls++;
    return feed;
  }

  @override
  Future<Result<ProductDetails>> getFeaturedProductDetails(
      {bool forceRefresh = false}) async {
    detailsCalls++;
    return details;
  }
}

FakeStoreRepository workingRepository() => FakeStoreRepository(
      feed: Ok(sampleFeed()),
      details: Ok(sampleDetails()),
    );

FakeStoreRepository failingRepository() => FakeStoreRepository(
      feed: const Err(NetworkFailure('No internet connection.')),
      details: const Err(NetworkFailure('No internet connection.')),
    );
