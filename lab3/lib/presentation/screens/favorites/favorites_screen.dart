import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../logic/catalog/catalog_cubit.dart';
import '../../../logic/catalog/catalog_state.dart';
import '../../../logic/favorites/favorites_cubit.dart';
import '../../../logic/navigation/navigation_cubit.dart';
import '../../../logic/store_actions.dart';
import '../../widgets/product_grid.dart';
import '../../widgets/state_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, catalog) {
          if (catalog.isLoading) {
            return const LoadingView(message: 'Loading favorites…');
          }
          if (catalog.status == CatalogStatus.error) {
            return ErrorView(
              message: catalog.errorMessage ?? 'Could not load the products.',
              onRetry: () => context.reloadStore(),
            );
          }
          return BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favorites) {
              final products = catalog.allProducts
                  .where((p) => favorites.contains(p.id))
                  .toList();
              if (products.isEmpty) {
                return EmptyView(
                  icon: Icons.favorite_border,
                  title: 'No favorites yet',
                  message: 'Tap the heart on a product to save it here.',
                  actionLabel: 'Discover products',
                  onAction: () =>
                      context.read<NavigationCubit>().goTo(AppTab.discover),
                );
              }
              return ProductGrid(products: products);
            },
          );
        },
      ),
    );
  }
}
