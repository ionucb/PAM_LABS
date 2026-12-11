import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../../domain/usecases/get_home_feed.dart';
import 'home_state.dart';

/// Cubit-ul cunoaste doar use case-ul (Domain), nu si HTTP-ul sau JSON-ul.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeFeed) : super(const HomeLoading());

  final GetHomeFeed _getHomeFeed;

  Future<void> load({bool forceRefresh = false}) async {
    emit(const HomeLoading());
    final result = await _getHomeFeed(forceRefresh: forceRefresh);
    if (isClosed) return;
    switch (result) {
      case Ok(value: final feed):
        emit(feed.hasProducts ? HomeLoaded(feed) : const HomeEmpty());
      case Err(:final failure):
        emit(HomeError(failure.message));
    }
  }
}
