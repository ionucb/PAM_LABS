import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/core/error/exceptions.dart';
import 'package:gemstore/core/network/api_client.dart';
import 'package:gemstore/core/network/api_config.dart';
import 'package:gemstore/data/datasources/store_remote_data_source.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers.dart';

StoreRemoteDataSource dataSourceWith(MockClientHandler handler) =>
    StoreRemoteDataSourceImpl(
      ApiClient(baseUrl: ApiConfig.baseUrl, httpClient: MockClient(handler)),
    );

void main() {
  test('GET /feed is sent to the right URL and parsed', () async {
    late Uri requested;
    final source = dataSourceWith((request) async {
      requested = request.url;
      return http.Response.bytes(
        utf8.encode(fixture('feed.json')),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final feed = await source.fetchFeed();

    expect(requested.toString(),
        'https://test-api-jlbn.onrender.com/lab2026/v1/feed');
    expect(feed.featureProducts, hasLength(3));
  });

  test('GET /feed/details unwraps the "product" object', () async {
    final source = dataSourceWith(
        (_) async => http.Response.bytes(utf8.encode(fixture('details.json')), 200));

    final details = await source.fetchFeedDetails();

    expect(details.product.name, 'Sportwear Set');
  });

  test('HTTP 500 throws ServerException', () async {
    final source =
        dataSourceWith((_) async => http.Response('Internal error', 500));

    await expectLater(source.fetchFeed(), throwsA(isA<ServerException>()));
  });

  test('invalid JSON throws ParsingException', () async {
    final source = dataSourceWith((_) async => http.Response('<html>', 200));

    await expectLater(source.fetchFeed(), throwsA(isA<ParsingException>()));
  });

  test('a connection error throws NetworkException', () async {
    final source = dataSourceWith(
        (_) async => throw http.ClientException('Connection refused'));

    await expectLater(source.fetchFeed(), throwsA(isA<NetworkException>()));
  });
}
