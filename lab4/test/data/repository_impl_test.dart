import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/core/error/exceptions.dart';
import 'package:gemstore/core/error/failures.dart';
import 'package:gemstore/core/result.dart';
import 'package:gemstore/data/datasources/store_remote_data_source.dart';
import 'package:gemstore/data/models/home_feed_model.dart';
import 'package:gemstore/data/models/product_details_model.dart';
import 'package:gemstore/data/repositories/store_repository_impl.dart';

import '../helpers.dart';

class _FakeRemote implements StoreRemoteDataSource {
  Object? feedError;
  int feedCalls = 0;

  @override
  Future<HomeFeedModel> fetchFeed() async {
    feedCalls++;
    final error = feedError;
    if (error != null) throw error;
    return HomeFeedModel.fromJson(fixtureJson('feed.json'));
  }

  @override
  Future<ProductDetailsModel> fetchFeedDetails() async =>
      ProductDetailsModel.fromJson(
          fixtureJson('details.json')['product'] as Map<String, dynamic>);
}

void main() {
  late _FakeRemote remote;
  late StoreRepositoryImpl repository;

  setUp(() {
    remote = _FakeRemote();
    repository = StoreRepositoryImpl(remote);
  });

  test('returns Ok with the entity and caches it', () async {
    final first = await repository.getHomeFeed();
    final second = await repository.getHomeFeed();

    expect(first, isA<Ok>());
    expect(second.valueOrNull?.storeName, 'GemStore');
    expect(remote.feedCalls, 1);
  });

  test('forceRefresh calls the server again', () async {
    await repository.getHomeFeed();
    await repository.getHomeFeed(forceRefresh: true);
    expect(remote.feedCalls, 2);
  });

  test('parallel requests share one HTTP call', () async {
    await Future.wait([repository.getHomeFeed(), repository.getHomeFeed()]);
    expect(remote.feedCalls, 1);
  });

  test('maps NetworkException to NetworkFailure', () async {
    remote.feedError = const NetworkException('offline');
    final result = await repository.getHomeFeed();
    expect((result as Err).failure, isA<NetworkFailure>());
  });

  test('maps ServerException to ServerFailure with the status code', () async {
    remote.feedError = const ServerException(503, 'down');
    final result = await repository.getHomeFeed();
    final failure = (result as Err).failure;
    expect(failure, isA<ServerFailure>());
    expect((failure as ServerFailure).statusCode, 503);
  });
}
