import '../../core/error/exceptions.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../models/home_feed_model.dart';
import '../models/json_utils.dart';
import '../models/product_details_model.dart';

/// Sursa de date la distanta: vorbeste cu serviciul REST.
abstract interface class StoreRemoteDataSource {
  Future<HomeFeedModel> fetchFeed();

  Future<ProductDetailsModel> fetchFeedDetails();
}

class StoreRemoteDataSourceImpl implements StoreRemoteDataSource {
  StoreRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<HomeFeedModel> fetchFeed() async {
    final json = await _client.getJson(ApiConfig.feedPath);
    // Accepta si un eventual obiect "homePage" in jurul datelor.
    final body = readObject(json, 'homePage') ?? json;
    return _parse(() => HomeFeedModel.fromJson(body));
  }

  @override
  Future<ProductDetailsModel> fetchFeedDetails() async {
    final json = await _client.getJson(ApiConfig.feedDetailsPath);
    final body = readObject(json, 'product') ??
        readObject(readObject(json, 'productPage') ?? const {}, 'product') ??
        json;
    return _parse(() => ProductDetailsModel.fromJson(body));
  }

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException catch (e) {
      throw ParsingException(e.message);
    } on TypeError catch (e) {
      throw ParsingException('Unexpected data format: $e');
    }
  }
}
