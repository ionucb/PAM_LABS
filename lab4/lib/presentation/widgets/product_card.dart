import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/product.dart';
import 'app_network_image.dart';
import 'favorite_button.dart';
import 'price_text.dart';

/// Card de produs folosit in liste orizontale, grile si favorite.
/// Are nevoie de o inaltime limitata (o ofera grila sau parintele).
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: AppNetworkImage(
                    url: product.imageUrl,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(productId: product.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          PriceText(price: product.price, currency: product.currency),
        ],
      ),
    );
  }
}
