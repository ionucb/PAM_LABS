import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../screens/product_details/product_details_screen.dart';
import 'product_card.dart';

class ProductHorizontalList extends StatelessWidget {
  const ProductHorizontalList({
    super.key,
    required this.products,
    this.height = 260,
    this.itemWidth = 150,
  });

  final List<Product> products;
  final double height;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: itemWidth,
            child: ProductCard(
              product: product,
              onTap: () => ProductDetailsScreen.open(context, product),
            ),
          );
        },
      ),
    );
  }
}
