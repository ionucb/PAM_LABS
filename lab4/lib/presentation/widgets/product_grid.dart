import 'package:flutter/material.dart';

import '../../domain/entities/product.dart';
import '../screens/product_details/product_details_screen.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.padding});

  final List<Product> products;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 600 ? 3 : 2;
        return GridView.builder(
          padding: padding ?? const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 20,
            crossAxisSpacing: 16,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: () => ProductDetailsScreen.open(context, product),
            );
          },
        );
      },
    );
  }
}
