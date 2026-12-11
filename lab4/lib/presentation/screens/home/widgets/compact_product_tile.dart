import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/product.dart';
import '../../../widgets/app_network_image.dart';
import '../../../widgets/price_text.dart';

/// Element compact (imagine mica + text) folosit la sectiunea "Recommended".
class CompactProductTile extends StatelessWidget {
  const CompactProductTile({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              AppNetworkImage(
                url: product.imageUrl,
                width: 60,
                height: 60,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    PriceText(price: product.price, currency: product.currency),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
