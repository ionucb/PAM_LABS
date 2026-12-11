import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/store_exception.dart';
import '../../data/repositories/store_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeLoading());

  final StoreRepository _repository;

  Future<void> load() async {
    emit(const HomeLoading());
    try {
      final data = await _repository.loadStore();
      if (isClosed) return;
      emit(data.home.hasProducts ? HomeLoaded(data.home) : const HomeEmpty());
    } on StoreException catch (e) {
      if (!isClosed) emit(HomeError(e.message));
    } catch (e) {
      if (!isClosed) emit(HomeError('Unexpected error: $e'));
    }
  }
}
