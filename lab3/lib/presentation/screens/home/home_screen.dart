import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/home_data.dart';
import '../../../logic/catalog/catalog_cubit.dart';
import '../../../logic/catalog/catalog_state.dart';
import '../../../logic/home/home_cubit.dart';
import '../../../logic/home/home_state.dart';
import '../../../logic/navigation/navigation_cubit.dart';
import '../../../logic/store_actions.dart';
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
            actions: const [_DataMenu()],
          ),
          body: switch (state) {
            HomeLoading() => const LoadingView(message: 'Loading the store…'),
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

/// Meniu pentru demonstrarea starilor (reincarcare / eroare simulata).
class _DataMenu extends StatelessWidget {
  const _DataMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<bool>(
      tooltip: 'Data options',
      icon: const Icon(Icons.more_vert),
      onSelected: (simulateError) =>
          context.reloadStore(simulateError: simulateError),
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: false,
          child: ListTile(
            leading: Icon(Icons.refresh),
            title: Text('Reload data'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: true,
          child: ListTile(
            leading: Icon(Icons.bug_report_outlined),
            title: Text('Simulate error'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data});

  final HomeData data;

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
