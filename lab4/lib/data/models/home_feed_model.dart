import '../../domain/entities/banners.dart';
import '../../domain/entities/home_feed.dart';
import 'json_utils.dart';
import 'product_model.dart';

class HeroBannerModel {
  const HeroBannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.action,
    required this.slides,
    required this.activeSlide,
  });

  factory HeroBannerModel.fromJson(Json json) => HeroBannerModel(
        id: readString(json, 'id'),
        title: readString(json, 'title'),
        imageUrl: readString(json, 'imageUrl'),
        action: readString(json, 'action', 'View collection'),
        slides: readInt(json, 'slides', 1),
        activeSlide: readInt(json, 'activeSlide'),
      );

  final String id;
  final String title;
  final String imageUrl;
  final String action;
  final int slides;
  final int activeSlide;

  Json toJson() => {
        'id': id,
        'title': title,
        'imageUrl': imageUrl,
        'action': action,
        'slides': slides,
        'activeSlide': activeSlide,
      };

  HeroBanner toEntity() {
    final slideCount = slides.clamp(1, 10);
    return HeroBanner(
      id: id,
      title: title,
      imageUrl: imageUrl,
      actionLabel: action,
      slides: slideCount,
      activeSlide: activeSlide.clamp(0, slideCount - 1),
    );
  }
}

class PromoBannerModel {
  const PromoBannerModel({
    required this.id,
    required this.label,
    required this.title,
    required this.imageUrl,
  });

  factory PromoBannerModel.fromJson(Json json) => PromoBannerModel(
        id: readString(json, 'id'),
        label: readString(json, 'label'),
        title: readString(json, 'title'),
        imageUrl: readString(json, 'imageUrl'),
      );

  final String id;
  final String label;
  final String title;
  final String imageUrl;

  Json toJson() => {
        if (id.isNotEmpty) 'id': id,
        'label': label,
        'title': title,
        'imageUrl': imageUrl,
      };

  PromoBanner toEntity() =>
      PromoBanner(id: id, label: label, title: title, imageUrl: imageUrl);
}

class CategoryPromoModel {
  const CategoryPromoModel({
    required this.id,
    required this.category,
    required this.title,
    required this.imageUrl,
  });

  factory CategoryPromoModel.fromJson(Json json) => CategoryPromoModel(
        id: readString(json, 'id'),
        category: readString(json, 'category'),
        title: readString(json, 'title'),
        imageUrl: readString(json, 'imageUrl'),
      );

  final String id;
  final String category;
  final String title;
  final String imageUrl;

  Json toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'imageUrl': imageUrl,
      };

  CategoryPromo toEntity() => CategoryPromo(
      id: id, category: category, title: title, imageUrl: imageUrl);
}

/// Raspunsul complet de la GET /feed.
class HomeFeedModel {
  const HomeFeedModel({
    required this.storeName,
    required this.categories,
    required this.heroBanner,
    required this.featureProducts,
    required this.newCollection,
    required this.recommended,
    required this.topCollections,
    required this.categoryPromos,
  });

  factory HomeFeedModel.fromJson(Json json) {
    final hero = readObject(json, 'heroBanner');
    final newCollection = readObject(json, 'newCollection');
    return HomeFeedModel(
      storeName: readString(json, 'storeName', 'GemStore'),
      categories: readList(json, 'categories', CategoryModel.fromJson),
      heroBanner: hero == null ? null : HeroBannerModel.fromJson(hero),
      featureProducts: readList(json, 'featureProducts', ProductModel.fromJson),
      newCollection:
          newCollection == null ? null : PromoBannerModel.fromJson(newCollection),
      recommended: readList(json, 'recommended', ProductModel.fromJson),
      topCollections:
          readList(json, 'topCollections', PromoBannerModel.fromJson),
      categoryPromos:
          readList(json, 'categoryPromos', CategoryPromoModel.fromJson),
    );
  }

  final String storeName;
  final List<CategoryModel> categories;
  final HeroBannerModel? heroBanner;
  final List<ProductModel> featureProducts;
  final PromoBannerModel? newCollection;
  final List<ProductModel> recommended;
  final List<PromoBannerModel> topCollections;
  final List<CategoryPromoModel> categoryPromos;

  Json toJson() => {
        'storeName': storeName,
        'categories': categories.map((c) => c.toJson()).toList(),
        if (heroBanner != null) 'heroBanner': heroBanner!.toJson(),
        'featureProducts': featureProducts.map((p) => p.toJson()).toList(),
        if (newCollection != null) 'newCollection': newCollection!.toJson(),
        'recommended': recommended.map((p) => p.toJson()).toList(),
        'topCollections': topCollections.map((b) => b.toJson()).toList(),
        'categoryPromos': categoryPromos.map((p) => p.toJson()).toList(),
      };

  HomeFeed toEntity() => HomeFeed(
        storeName: storeName,
        categories: categories.map((c) => c.toEntity()).toList(),
        heroBanner: heroBanner?.toEntity(),
        featureProducts: featureProducts.map((p) => p.toEntity()).toList(),
        newCollection: newCollection?.toEntity(),
        recommended: recommended.map((p) => p.toEntity()).toList(),
        topCollections: topCollections.map((b) => b.toEntity()).toList(),
        categoryPromos: categoryPromos.map((p) => p.toEntity()).toList(),
      );
}
