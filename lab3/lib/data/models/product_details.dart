import 'package:equatable/equatable.dart';
import 'package:flutter/painting.dart';

import '../../core/utils/formatters.dart';
import 'json_utils.dart';
import 'product.dart';

class ColorOption extends Equatable {
  const ColorOption({required this.id, required this.name, required this.hex});

  factory ColorOption.fromJson(Json json) => ColorOption(
        id: requireString(json, 'id'),
        name: readString(json, 'name'),
        hex: readString(json, 'value', '#999999'),
      );

  final String id;
  final String name;
  final String hex;

  Color get color => parseHexColor(hex);

  @override
  List<Object?> get props => [id, name, hex];
}

class RatingShare extends Equatable {
  const RatingShare({required this.stars, required this.percentage});

  factory RatingShare.fromJson(Json json) => RatingShare(
        stars: readInt(json, 'stars'),
        percentage: readInt(json, 'percentage').clamp(0, 100),
      );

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

  factory Review.fromJson(Json json) => Review(
        id: requireString(json, 'id'),
        author: readString(json, 'author', 'Anonymous'),
        avatarUrl: readString(json, 'avatarUrl'),
        rating: readDouble(json, 'rating'),
        createdAtLabel: readString(json, 'createdAtLabel'),
        text: readString(json, 'text'),
      );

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

/// Detaliile complete ale unui produs (`productPage.product` din JSON).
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

  factory ProductDetails.fromJson(Json json,
      {required String defaultCategoryId}) {
    final product =
        Product.fromJson(json, defaultCategoryId: defaultCategoryId);
    final gallery = readStringList(json, 'galleryImageUrls');
    final availabilityJson = readObject(json, 'sizeAvailability') ?? const {};
    final actions = readObject(json, 'actions') ?? const <String, dynamic>{};

    return ProductDetails(
      product: product,
      galleryImageUrls: gallery.isEmpty ? [product.imageUrl] : gallery,
      rating: json['rating'] == null ? null : readDouble(json, 'rating'),
      ratingCount: readInt(json, 'ratingCount'),
      reviewCount: readInt(json, 'reviewCount'),
      description: readString(json, 'description'),
      colors: readList(json, 'availableColors', ColorOption.fromJson),
      initialColorId: json['selectedColor'] as String?,
      sizes: readStringList(json, 'availableSizes'),
      initialSize: json['selectedSize'] as String?,
      sizeAvailability: {
        for (final entry in availabilityJson.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      },
      ratingBreakdown: readList(json, 'ratingBreakdown', RatingShare.fromJson),
      reviews: readList(json, 'reviews', Review.fromJson),
      similarProducts: readList(
        json,
        'similarProducts',
        (item) => Product.fromJson(item, defaultCategoryId: defaultCategoryId),
      ),
      isFavorite: readBool(actions, 'isFavorite'),
      canAddToCart: readBool(actions, 'canAddToCart', true),
      addToCartLabel: readString(actions, 'addToCartLabel', 'Add To Cart'),
    );
  }

  /// Detalii minimale pentru produsele care nu au pagina dedicata in JSON.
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
