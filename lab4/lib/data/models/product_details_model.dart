import '../../domain/entities/product_details.dart';
import 'json_utils.dart';
import 'product_model.dart';

class ColorOptionModel {
  const ColorOptionModel({
    required this.id,
    required this.name,
    required this.value,
  });

  factory ColorOptionModel.fromJson(Json json) => ColorOptionModel(
        id: requireString(json, 'id'),
        name: readString(json, 'name'),
        value: readString(json, 'value', '#999999'),
      );

  final String id;
  final String name;
  final String value;

  Json toJson() => {'id': id, 'name': name, 'value': value};

  ColorOption toEntity() => ColorOption(id: id, name: name, hex: value);
}

class RatingShareModel {
  const RatingShareModel({required this.stars, required this.percentage});

  factory RatingShareModel.fromJson(Json json) => RatingShareModel(
        stars: readInt(json, 'stars'),
        percentage: readInt(json, 'percentage'),
      );

  final int stars;
  final int percentage;

  Json toJson() => {'stars': stars, 'percentage': percentage};

  RatingShare toEntity() =>
      RatingShare(stars: stars, percentage: percentage.clamp(0, 100));
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.rating,
    required this.createdAtLabel,
    required this.text,
  });

  factory ReviewModel.fromJson(Json json) => ReviewModel(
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

  Json toJson() => {
        'id': id,
        'author': author,
        'avatarUrl': avatarUrl,
        'rating': rating,
        'createdAtLabel': createdAtLabel,
        'text': text,
      };

  Review toEntity() => Review(
        id: id,
        author: author,
        avatarUrl: avatarUrl,
        rating: rating,
        createdAtLabel: createdAtLabel,
        text: text,
      );
}

/// Obiectul `product` din raspunsul de la GET /feed/details.
class ProductDetailsModel {
  const ProductDetailsModel({
    required this.product,
    required this.mainImageUrl,
    required this.galleryImageUrls,
    required this.rating,
    required this.ratingCount,
    required this.reviewCount,
    required this.description,
    required this.descriptionExpanded,
    required this.availableColors,
    required this.selectedColor,
    required this.availableSizes,
    required this.selectedSize,
    required this.sizeAvailability,
    required this.ratingBreakdown,
    required this.reviews,
    required this.similarProducts,
    required this.isFavorite,
    required this.canAddToCart,
    required this.addToCartLabel,
  });

  factory ProductDetailsModel.fromJson(Json json) {
    final availability = readObject(json, 'sizeAvailability') ?? const {};
    final actions = readObject(json, 'actions') ?? const <String, dynamic>{};
    return ProductDetailsModel(
      product: ProductModel.fromJson(json),
      mainImageUrl: readString(json, 'mainImageUrl'),
      galleryImageUrls: readStringList(json, 'galleryImageUrls'),
      rating: readNullableDouble(json, 'rating'),
      ratingCount: readInt(json, 'ratingCount'),
      reviewCount: readInt(json, 'reviewCount'),
      description: readString(json, 'description'),
      descriptionExpanded: readBool(json, 'descriptionExpanded'),
      availableColors:
          readList(json, 'availableColors', ColorOptionModel.fromJson),
      selectedColor: readNullableString(json, 'selectedColor'),
      availableSizes: readStringList(json, 'availableSizes'),
      selectedSize: readNullableString(json, 'selectedSize'),
      sizeAvailability: {
        for (final entry in availability.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      },
      ratingBreakdown:
          readList(json, 'ratingBreakdown', RatingShareModel.fromJson),
      reviews: readList(json, 'reviews', ReviewModel.fromJson),
      similarProducts:
          readList(json, 'similarProducts', ProductModel.fromJson),
      isFavorite: readBool(actions, 'isFavorite'),
      canAddToCart: readBool(actions, 'canAddToCart', true),
      addToCartLabel: readString(actions, 'addToCartLabel', 'Add To Cart'),
    );
  }

  final ProductModel product;
  final String mainImageUrl;
  final List<String> galleryImageUrls;
  final double? rating;
  final int ratingCount;
  final int reviewCount;
  final String description;
  final bool descriptionExpanded;
  final List<ColorOptionModel> availableColors;
  final String? selectedColor;
  final List<String> availableSizes;
  final String? selectedSize;
  final Map<String, bool> sizeAvailability;
  final List<RatingShareModel> ratingBreakdown;
  final List<ReviewModel> reviews;
  final List<ProductModel> similarProducts;
  final bool isFavorite;
  final bool canAddToCart;
  final String addToCartLabel;

  Json toJson() => {
        'id': product.id,
        'name': product.name,
        'price': product.price,
        'currency': product.currency,
        'mainImageUrl': mainImageUrl,
        'galleryImageUrls': galleryImageUrls,
        if (rating != null) 'rating': rating,
        'ratingCount': ratingCount,
        'reviewCount': reviewCount,
        'description': description,
        'descriptionExpanded': descriptionExpanded,
        'availableColors': availableColors.map((c) => c.toJson()).toList(),
        if (selectedColor != null) 'selectedColor': selectedColor,
        'availableSizes': availableSizes,
        if (selectedSize != null) 'selectedSize': selectedSize,
        'sizeAvailability': sizeAvailability,
        'ratingBreakdown': ratingBreakdown.map((r) => r.toJson()).toList(),
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'similarProducts': similarProducts.map((p) => p.toJson()).toList(),
        'actions': {
          'isFavorite': isFavorite,
          'canAddToCart': canAddToCart,
          'addToCartLabel': addToCartLabel,
        },
      };

  ProductDetails toEntity() {
    final productEntity = product.toEntity();
    return ProductDetails(
      product: productEntity,
      galleryImageUrls: galleryImageUrls.isEmpty
          ? [productEntity.imageUrl]
          : galleryImageUrls,
      rating: rating,
      ratingCount: ratingCount,
      reviewCount: reviewCount,
      description: description,
      colors: availableColors.map((c) => c.toEntity()).toList(),
      initialColorId: selectedColor,
      sizes: availableSizes,
      initialSize: selectedSize,
      sizeAvailability: sizeAvailability,
      ratingBreakdown: ratingBreakdown.map((r) => r.toEntity()).toList(),
      reviews: reviews.map((r) => r.toEntity()).toList(),
      similarProducts: similarProducts.map((p) => p.toEntity()).toList(),
      isFavorite: isFavorite,
      canAddToCart: canAddToCart,
      addToCartLabel: addToCartLabel,
    );
  }
}
