import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_product_details.dart';
import '../../cubits/product_details/product_details_cubit.dart';
import '../../cubits/product_details/product_details_state.dart';
import '../../widgets/price_text.dart';
import '../../widgets/product_horizontal_list.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import 'widgets/option_selectors.dart';
import 'widgets/product_gallery.dart';
import 'widgets/reviews_section.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  /// Navigare catre pagina de detalii.
  static Future<void> open(BuildContext context, Product product) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProductDetailsCubit(
              context.read<GetProductDetails>(), product.id)
            ..load(),
      child: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) {
          return switch (state) {
            ProductDetailsLoading() => Scaffold(
                appBar: AppBar(title: Text(product.name)),
                body: const LoadingView(message: 'Loading product…'),
              ),
            ProductDetailsError(:final message) => Scaffold(
                appBar: AppBar(title: Text(product.name)),
                body: ErrorView(
                  message: message,
                  onRetry: () => context.read<ProductDetailsCubit>().load(),
                ),
              ),
            final ProductDetailsLoaded loaded => _LoadedView(state: loaded),
          };
        },
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  const _LoadedView({required this.state});

  final ProductDetailsLoaded state;

  void _addToCart(BuildContext context) {
    final details = [
      if (state.selectedColorName != null) state.selectedColorName!,
      if (state.selectedSize != null) state.selectedSize!,
    ].join(', ');
    final name = state.details.product.name;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(details.isEmpty
            ? '$name added to cart'
            : '$name ($details) added to cart'),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductDetailsCubit>();
    final details = state.details;
    final product = details.product;
    final rating = details.rating;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProductGallery(
            productId: product.id,
            imageUrls: details.galleryImageUrls,
            index: state.imageIndex,
            onPageChanged: cubit.showImage,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    PriceText(
                      price: product.price,
                      currency: product.currency,
                      fontSize: 22,
                    ),
                  ],
                ),
                if (rating != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingStars(rating: rating),
                      const SizedBox(width: 6),
                      Text('(${details.ratingCount})',
                          style: const TextStyle(color: AppColors.grey)),
                    ],
                  ),
                ],
                if (details.colors.isNotEmpty || details.sizes.isNotEmpty) ...[
                  const Divider(height: 32),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (details.colors.isNotEmpty)
                        Expanded(
                          child: _Labeled(
                            label: 'Color',
                            child: ColorSelector(
                              colors: details.colors,
                              selectedId: state.selectedColorId,
                              onSelected: cubit.selectColor,
                            ),
                          ),
                        ),
                      if (details.sizes.isNotEmpty)
                        Expanded(
                          child: _Labeled(
                            label: 'Size',
                            child: SizeSelector(
                              sizes: details.sizes,
                              selected: state.selectedSize,
                              isAvailable: details.isSizeAvailable,
                              onSelected: cubit.selectSize,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (details.description.isNotEmpty) ...[
                  const Divider(height: 32),
                  _Labeled(
                    label: 'Description',
                    child: _ExpandableText(
                      text: details.description,
                      expanded: state.isDescriptionExpanded,
                      onToggle: cubit.toggleDescription,
                    ),
                  ),
                ],
                if (details.hasReviews) ...[
                  const Divider(height: 32),
                  _Labeled(
                    label: 'Reviews',
                    child: ReviewsSection(details: details),
                  ),
                ],
              ],
            ),
          ),
          if (details.similarProducts.isNotEmpty) ...[
            const SectionHeader(title: 'Similar Product'),
            ProductHorizontalList(products: details.similarProducts),
          ],
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: state.canAddToCart ? () => _addToCart(context) : null,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(details.addToCartLabel),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _ExpandableText extends StatelessWidget {
  const _ExpandableText({
    required this.text,
    required this.expanded,
    required this.onToggle,
  });

  final String text;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Text(
            text,
            maxLines: expanded ? null : 3,
            overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.grey, height: 1.5),
          ),
        ),
        TextButton(
          onPressed: onToggle,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: AppColors.primary,
          ),
          child: Text(expanded ? 'Show less' : 'Read more'),
        ),
      ],
    );
  }
}
