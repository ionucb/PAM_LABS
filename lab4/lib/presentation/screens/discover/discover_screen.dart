import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../cubits/catalog/catalog_cubit.dart';
import '../../cubits/catalog/catalog_filters.dart';
import '../../cubits/catalog/catalog_state.dart';
import '../../cubits/store_actions.dart';
import '../../widgets/app_search_field.dart';
import '../../widgets/category_selector.dart';
import '../../widgets/product_grid.dart';
import '../../widgets/state_views.dart';
import 'widgets/filter_sheet.dart';

/// Catalogul: cautare, filtrare pe categorie / pret, sortare.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<CatalogCubit>().state.filters.query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilters(CatalogFilters filters) async {
    final cubit = context.read<CatalogCubit>();
    final result = await FilterSheet.show(
      context,
      priceRange: filters.priceRange,
      sort: filters.sort,
    );
    if (result != null) {
      cubit.applySheetFilters(priceRange: result.priceRange, sort: result.sort);
    }
  }

  void _resetAll() {
    _searchController.clear();
    context.read<CatalogCubit>().resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CatalogCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: AppSearchField(
                        controller: _searchController,
                        hintText: 'Search products',
                        onChanged: cubit.search,
                        onClear: cubit.clearSearch,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Badge(
                      isLabelVisible: state.filters.activeSheetFilters > 0,
                      label: Text('${state.filters.activeSheetFilters}'),
                      child: IconButton.filledTonal(
                        tooltip: 'Filter',
                        onPressed: () => _openFilters(state.filters),
                        icon: const Icon(Icons.tune),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.categories.isNotEmpty)
                CategorySelector(
                  categories: state.categories,
                  selectedId: state.filters.categoryId,
                  onSelected: cubit.selectCategory,
                  showAllOption: true,
                ),
              Expanded(child: _buildBody(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, CatalogState state) {
    switch (state.status) {
      case CatalogStatus.initial:
      case CatalogStatus.loading:
        return const LoadingView(
            message: 'Loading products…\n'
                'The first request can take up to a minute.');
      case CatalogStatus.error:
        return ErrorView(
          message: state.errorMessage ?? 'Could not load the products.',
          onRetry: () => context.reloadStore(),
        );
      case CatalogStatus.empty:
        return EmptyView(
          icon: Icons.search_off_rounded,
          title: 'No products found',
          message: state.hasData
              ? 'Try another search term, category or filter.'
              : 'The store has no products yet.',
          actionLabel: state.filters.hasAny ? 'Reset filters' : null,
          onAction: _resetAll,
        );
      case CatalogStatus.success:
        return Column(
          children: [
            _ResultsBar(
              count: state.visibleProducts.length,
              sort: state.filters.sort,
              onSortChanged: context.read<CatalogCubit>().setSort,
            ),
            Expanded(child: ProductGrid(products: state.visibleProducts)),
          ],
        );
    }
  }
}

class _ResultsBar extends StatelessWidget {
  const _ResultsBar({
    required this.count,
    required this.sort,
    required this.onSortChanged,
  });

  final int count;
  final SortOption sort;
  final ValueChanged<SortOption> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              count == 1 ? '1 product' : '$count products',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          PopupMenuButton<SortOption>(
            tooltip: 'Sort',
            initialValue: sort,
            onSelected: onSortChanged,
            itemBuilder: (context) => [
              for (final option in SortOption.values)
                PopupMenuItem(value: option, child: Text(option.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.sort, size: 18, color: AppColors.grey),
                  const SizedBox(width: 6),
                  Text(sort.label,
                      style: const TextStyle(color: AppColors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
