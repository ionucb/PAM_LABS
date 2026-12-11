import '../../core/result.dart';
import '../entities/home_feed.dart';
import '../repositories/store_repository.dart';

class GetHomeFeed {
  const GetHomeFeed(this._repository);

  final StoreRepository _repository;

  Future<Result<HomeFeed>> call({bool forceRefresh = false}) =>
      _repository.getHomeFeed(forceRefresh: forceRefresh);
}
