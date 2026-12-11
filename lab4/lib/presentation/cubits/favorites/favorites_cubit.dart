import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/get_catalog.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.ids = const {}});

  final Set<String> ids;

  bool contains(String productId) => ids.contains(productId);

  int get count => ids.length;

  @override
  List<Object?> get props => [ids];
}

/// Lista de produse favorite (adaugare / eliminare).
/// Favoritele initiale vin de la server (`actions.isFavorite`).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._getCatalog) : super(const FavoritesState());

  final GetCatalog _getCatalog;
  bool _seeded = false;

  Future<void> init() async {
    if (_seeded) return;
    final catalog = (await _getCatalog()).valueOrNull;
    // In caz de eroare, mesajul este deja afisat de Home / Discover.
    if (catalog == null || isClosed || _seeded) return;
    _seeded = true;
    if (catalog.initialFavoriteIds.isNotEmpty) {
      emit(FavoritesState(ids: {...state.ids, ...catalog.initialFavoriteIds}));
    }
  }

  void toggle(String productId) {
    final ids = {...state.ids};
    if (!ids.remove(productId)) ids.add(productId);
    emit(FavoritesState(ids: ids));
  }

  bool isFavorite(String productId) => state.contains(productId);
}
