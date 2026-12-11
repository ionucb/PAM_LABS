import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/result.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/product_details.dart';
import '../../domain/repositories/store_repository.dart';
import '../datasources/store_remote_data_source.dart';

/// Implementarea repository-ului din Domain.
/// - apeleaza sursa de date la distanta;
/// - tine raspunsurile in cache (in memorie);
/// - transforma modelele (DTO) in entitati;
/// - transforma exceptiile in Failure.
class StoreRepositoryImpl implements StoreRepository {
  StoreRepositoryImpl(this._remote);

  final StoreRemoteDataSource _remote;

  late final _CachedCall<HomeFeed> _feed = _CachedCall(() async {
    final model = await _remote.fetchFeed();
    return model.toEntity();
  });

  late final _CachedCall<ProductDetails> _details = _CachedCall(() async {
    final model = await _remote.fetchFeedDetails();
    return model.toEntity();
  });

  @override
  Future<Result<HomeFeed>> getHomeFeed({bool forceRefresh = false}) =>
      _guard(() => _feed.get(forceRefresh: forceRefresh));

  @override
  Future<Result<ProductDetails>> getFeaturedProductDetails(
          {bool forceRefresh = false}) =>
      _guard(() => _details.get(forceRefresh: forceRefresh));

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message, statusCode: e.statusCode));
    } on ParsingException catch (e) {
      return Err(ParsingFailure('Could not read the server response. ${e.message}'));
    } catch (e) {
      return Err(UnexpectedFailure('Unexpected error: $e'));
    }
  }
}

/// Cache in memorie pentru un apel asincron. Daca acelasi apel este cerut
/// de mai multe ecrane in acelasi timp, se face o singura cerere HTTP.
class _CachedCall<T> {
  _CachedCall(this._fetch);

  final Future<T> Function() _fetch;
  T? _value;
  Future<T>? _pending;

  Future<T> get({bool forceRefresh = false}) {
    final value = _value;
    if (!forceRefresh && value != null) return Future.value(value);
    return _pending ??= _fetch().then((result) {
      _value = result;
      return result;
    }).whenComplete(() => _pending = null);
  }
}
