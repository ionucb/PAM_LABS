import 'package:equatable/equatable.dart';

import 'product.dart';

class ColorOption extends Equatable {
  const ColorOption({required this.id, required this.name, required this.hex});

  final String id;
  final String name;

  /// Culoarea in format "#RRGGBB" (convertita in `Color` in Presentation).
  final String hex;

  @override
  List<Object?> get props => [id, name, hex];
}

class RatingShare extends Equatable {
  const RatingShare({required this.stars, required this.percentage});

  final int stars;
  final int percentage;

  @override
  List<Object?> get props => [stars, percentage];
}

class Review extends Equatable {
  const Review({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.rating,
    required this.createdAtLabel,
    required this.text,
  });

  final String id;
  final String author;
  final String avatarUrl;
  final double rating;
  final String createdAtLabel;
  final String text;

  @override
  List<Object?> get props =>
      [id, author, avatarUrl, rating, createdAtLabel, text];
}

/// Detaliile complete ale unui produs (raspunsul de la GET /feed/details).
class ProductDetails extends Equatable {
  const ProductDetails({
    required this.product,
    required this.galleryImageUrls,
    this.rating,
    this.ratingCount = 0,
    this.reviewCount = 0,
    this.description = '',
    this.colors = const [],
    this.initialColorId,
    this.sizes = const [],
    this.initialSize,
    this.sizeAvailability = const {},
    this.ratingBreakdown = const [],
    this.reviews = const [],
    this.similarProducts = const [],
    this.isFavorite = false,
    this.canAddToCart = true,
    this.addToCartLabel = 'Add To Cart',
  });

  /// Detalii minimale pentru un produs care nu are pagina dedicata pe server.
  factory ProductDetails.basic(Product product,
          {List<Product> similarProducts = const []}) =>
      ProductDetails(
        product: product,
        galleryImageUrls: [product.imageUrl],
        similarProducts: similarProducts,
      );

  final Product product;
  final List<String> galleryImageUrls;
  final double? rating;
  final int ratingCount;
  final int reviewCount;
  final String description;
  final List<ColorOption> colors;
  final String? initialColorId;
  final List<String> sizes;
  final String? initialSize;
  final Map<String, bool> sizeAvailability;
  final List<RatingShare> ratingBreakdown;
  final List<Review> reviews;
  final List<Product> similarProducts;
  final bool isFavorite;
  final bool canAddToCart;
  final String addToCartLabel;

  bool isSizeAvailable(String size) => sizeAvailability[size] ?? true;

  bool get hasReviews => ratingBreakdown.isNotEmpty || reviews.isNotEmpty;

  @override
  List<Object?> get props => [
        product,
        galleryImageUrls,
        rating,
        ratingCount,
        reviewCount,
        description,
        colors,
        initialColorId,
        sizes,
        initialSize,
        sizeAvailability,
        ratingBreakdown,
        reviews,
        similarProducts,
        isFavorite,
        canAddToCart,
        addToCartLabel,
      ];
}
