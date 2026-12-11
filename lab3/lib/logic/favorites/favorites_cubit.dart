import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/store_repository.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.ids = const {}});

  final Set<String> ids;

  bool contains(String productId) => ids.contains(productId);

  int get count => ids.length;

  @override
  List<Object?> get props => [ids];
}

/// Lista de produse favorite (adaugare / eliminare).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository) : super(const FavoritesState());

  final StoreRepository _repository;
  bool _seeded = false;

  /// Preia favoritele initiale din JSON (`actions.isFavorite`).
  Future<void> init() async {
    if (_seeded) return;
    try {
      final data = await _repository.loadStore();
      if (isClosed || _seeded) return;
      _seeded = true;
      final page = data.productPage;
      if (page != null && page.isFavorite) {
        emit(FavoritesState(ids: {...state.ids, page.product.id}));
      }
    } catch (_) {
      // Eroarea este deja afisata de ecranele Home / Discover.
    }
  }

  void toggle(String productId) {
    final ids = {...state.ids};
    if (!ids.remove(productId)) ids.add(productId);
    emit(FavoritesState(ids: ids));
  }

  bool isFavorite(String productId) => state.contains(productId);
}
