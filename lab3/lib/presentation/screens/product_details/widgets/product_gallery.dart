import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../widgets/app_network_image.dart';
import '../../../widgets/dots_indicator.dart';
import '../../../widgets/favorite_button.dart';

/// Galerie de imagini cu buton inapoi si buton de favorite deasupra.
class ProductGallery extends StatelessWidget {
  const ProductGallery({
    super.key,
    required this.productId,
    required this.imageUrls,
    required this.index,
    required this.onPageChanged,
    this.height = 420,
  });

  final String productId;
  final List<String> imageUrls;
  final int index;
  final ValueChanged<int> onPageChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              itemCount: imageUrls.length,
              onPageChanged: onPageChanged,
              itemBuilder: (context, i) => AppNetworkImage(url: imageUrls[i]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.translucentWhite,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const Spacer(),
                    FavoriteButton(productId: productId, size: 24),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 16,
            child: Center(
              child: DotsIndicator(
                count: imageUrls.length,
                index: index,
                activeColor: Colors.white,
                inactiveColor: AppColors.overlayDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
