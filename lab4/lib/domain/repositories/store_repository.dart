import '../../core/result.dart';
import '../entities/home_feed.dart';
import '../entities/product_details.dart';

/// Contractul definit in Domain si implementat in Data
/// (inversarea dependentelor din Clean Architecture).
abstract interface class StoreRepository {
  /// GET /feed
  Future<Result<HomeFeed>> getHomeFeed({bool forceRefresh = false});

  /// GET /feed/details – produsul prezentat pe pagina de detalii.
  Future<Result<ProductDetails>> getFeaturedProductDetails(
      {bool forceRefresh = false});
}
