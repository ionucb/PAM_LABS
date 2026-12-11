import 'package:equatable/equatable.dart';

import 'json_utils.dart';

/// Bannerul mare (carusel) de pe pagina principala.
class HeroBanner extends Equatable {
  const HeroBanner({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.actionLabel,
    required this.slides,
    required this.activeSlide,
  });

  factory HeroBanner.fromJson(Json json) {
    final slides = readInt(json, 'slides', 1).clamp(1, 10);
    return HeroBanner(
      id: readString(json, 'id'),
      title: readString(json, 'title'),
      imageUrl: readString(json, 'imageUrl'),
      actionLabel: readString(json, 'action', 'View collection'),
      slides: slides,
      activeSlide: readInt(json, 'activeSlide').clamp(0, slides - 1),
    );
  }

  final String id;
  final String title;
  final String imageUrl;
  final String actionLabel;
  final int slides;
  final int activeSlide;

  @override
  List<Object?> get props =>
      [id, title, imageUrl, actionLabel, slides, activeSlide];
}

/// Banner promotional: "New collection" si "Top collection".
class PromoBanner extends Equatable {
  const PromoBanner({
    required this.id,
    required this.label,
    required this.title,
    required this.imageUrl,
  });

  factory PromoBanner.fromJson(Json json) => PromoBanner(
        id: readString(json, 'id'),
        label: readString(json, 'label'),
        title: readString(json, 'title'),
        imageUrl: readString(json, 'imageUrl'),
      );

  final String id;
  final String label;
  final String title;
  final String imageUrl;

  @override
  List<Object?> get props => [id, label, title, imageUrl];
}

/// Carduri de tip "T-Shirts / The Office Life".
class CategoryPromo extends Equatable {
  const CategoryPromo({
    required this.id,
    required this.category,
    required this.title,
    required this.imageUrl,
  });

  factory CategoryPromo.fromJson(Json json) => CategoryPromo(
        id: readString(json, 'id'),
        category: readString(json, 'category'),
        title: readString(json, 'title'),
        imageUrl: readString(json, 'imageUrl'),
      );

  final String id;
  final String category;
  final String title;
  final String imageUrl;

  @override
  List<Object?> get props => [id, category, title, imageUrl];
}
