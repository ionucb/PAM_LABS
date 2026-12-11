import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositories/store_repository.dart';
import 'catalog/catalog_cubit.dart';
import 'favorites/favorites_cubit.dart';
import 'home/home_cubit.dart';

extension StoreActions on BuildContext {
  /// Reincarca datele din JSON pentru toate ecranele.
  /// Cu [simulateError] se poate demonstra starea Error.
  Future<void> reloadStore({bool simulateError = false}) async {
    read<StoreRepository>().reload(simulateError: simulateError);
    final home = read<HomeCubit>();
    final catalog = read<CatalogCubit>();
    final favorites = read<FavoritesCubit>();
    await Future.wait([home.load(), catalog.load(), favorites.init()]);
  }
}
