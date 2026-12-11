import 'core/network/api_client.dart';
import 'core/network/api_config.dart';
import 'data/datasources/store_remote_data_source.dart';
import 'data/repositories/store_repository_impl.dart';
import 'domain/repositories/store_repository.dart';
import 'domain/usecases/get_catalog.dart';
import 'domain/usecases/get_home_feed.dart';
import 'domain/usecases/get_product_details.dart';

/// "Composition root": aici se leaga straturile intre ele
/// (Data -> Domain -> Presentation). Este singurul loc care cunoaste
/// implementarile concrete.
class AppDependencies {
  AppDependencies._({
    required this.getHomeFeed,
    required this.getCatalog,
    required this.getProductDetails,
  });

  factory AppDependencies.create() {
    final apiClient = ApiClient(
      baseUrl: ApiConfig.baseUrl,
      timeout: ApiConfig.timeout,
    );
    final remote = StoreRemoteDataSourceImpl(apiClient);
    return AppDependencies.fromRepository(StoreRepositoryImpl(remote));
  }

  /// Folosit si in teste, cu un repository fals.
  factory AppDependencies.fromRepository(StoreRepository repository) =>
      AppDependencies._(
        getHomeFeed: GetHomeFeed(repository),
        getCatalog: GetCatalog(repository),
        getProductDetails: GetProductDetails(repository),
      );

  final GetHomeFeed getHomeFeed;
  final GetCatalog getCatalog;
  final GetProductDetails getProductDetails;
}
