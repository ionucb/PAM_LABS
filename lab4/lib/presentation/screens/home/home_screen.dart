import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/home_feed.dart';
import '../../cubits/catalog/catalog_cubit.dart';
import '../../cubits/catalog/catalog_state.dart';
import '../../cubits/home/home_cubit.dart';
import '../../cubits/home/home_state.dart';
import '../../cubits/navigation/navigation_cubit.dart';
import '../../cubits/store_actions.dart';
import '../../widgets/category_selector.dart';
import '../../widgets/product_horizontal_list.dart';
import '../../widgets/promo_banner_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import '../product_details/product_details_screen.dart';
import 'widgets/compact_product_tile.dart';
import 'widgets/hero_banner_carousel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final title = switch (state) {
          HomeLoaded(:final data) => data.storeName,
          _ => 'GemStore',
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: const [_RefreshButton()],
          ),
          body: switch (state) {
            HomeLoading() => const LoadingView(
                message: 'Loading the store…\n'
                    'The first request can take up to a minute.'),
            HomeError(:final message) => ErrorView(
                message: message,
                onRetry: () => context.reloadStore(),
              ),
            HomeEmpty() => EmptyView(
                icon: Icons.storefront_outlined,
                title: 'The store is empty',
                message: 'There are no products to show right now.',
                actionLabel: 'Reload',
                onAction: () => context.reloadStore(),
              ),
            HomeLoaded(:final data) => _HomeContent(data: data),
          },
        );
      },
    );
  }
}

/// Butonul de reincarcare a datelor de la API.
class _RefreshButton extends StatelessWidget {
  const _RefreshButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Reload from server',
      icon: const Icon(Icons.refresh),
      onPressed: () => context.reloadStore(),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data});

  final HomeFeed data;

  @override
  Widget build(BuildContext context) {
    void openDiscover() =>
        context.read<NavigationCubit>().goTo(AppTab.discover);

    final hero = data.heroBanner;
    final newCollection = data.newCollection;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (data.categories.isNotEmpty)
          BlocSelector<CatalogCubit, CatalogState, String?>(
            selector: (state) => state.filters.categoryId,
            builder: (context, selectedId) => CategorySelector(
              categories: data.categories,
              selectedId: selectedId,
              onSelected: (id) {
                context.read<CatalogCubit>().selectCategory(id);
                openDiscover();
              },
            ),
          ),
        if (hero != null) ...[
          const SizedBox(height: 8),
          HeroBannerCarousel(banner: hero, onTap: openDiscover),
        ],
        if (data.featureProducts.isNotEmpty) ...[
          SectionHeader(title: 'Feature Products', onShowAll: openDiscover),
          ProductHorizontalList(products: data.featureProducts),
        ],
        if (newCollection != null) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: PromoBannerCard(
              imageUrl: newCollection.imageUrl,
              label: newCollection.label,
              title: newCollection.title,
              onTap: openDiscover,
            ),
          ),
        ],
        if (data.recommended.isNotEmpty) ...[
          SectionHeader(title: 'Recommended', onShowAll: openDiscover),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: data.recommended.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = data.recommended[index];
                return SizedBox(
                  width: 230,
                  child: CompactProductTile(
                    product: product,
                    onTap: () => ProductDetailsScreen.open(context, product),
                  ),
                );
              },
            ),
          ),
        ],
        if (data.topCollections.isNotEmpty) ...[
          SectionHeader(title: 'Top Collection', onShowAll: openDiscover),
          for (final (index, collection) in data.topCollections.indexed)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: PromoBannerCard(
                imageUrl: collection.imageUrl,
                label: collection.label,
                title: collection.title,
                height: 170,
                alignRight: index.isOdd,
                onTap: openDiscover,
              ),
            ),
        ],
        if (data.categoryPromos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final (index, promo) in data.categoryPromos.indexed) ...[
                  if (index > 0) const SizedBox(width: 16),
                  Expanded(
                    child: PromoBannerCard(
                      imageUrl: promo.imageUrl,
                      label: promo.category,
                      title: promo.title,
                      height: 200,
                      textWidthFactor: 1,
                      onTap: openDiscover,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
