import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'catalog/catalog_cubit.dart';
import 'favorites/favorites_cubit.dart';
import 'home/home_cubit.dart';

extension StoreActions on BuildContext {
  /// Cere din nou datele de la API (ignora cache-ul) pentru toate ecranele.
  Future<void> reloadStore() async {
    final home = read<HomeCubit>();
    final catalog = read<CatalogCubit>();
    final favorites = read<FavoritesCubit>();
    await Future.wait([
      home.load(forceRefresh: true),
      catalog.load(forceRefresh: true),
      favorites.init(),
    ]);
  }
}
