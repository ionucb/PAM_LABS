import 'package:equatable/equatable.dart';

class HeroBanner extends Equatable {
  const HeroBanner({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.actionLabel,
    required this.slides,
    required this.activeSlide,
  });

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

class PromoBanner extends Equatable {
  const PromoBanner({
    required this.id,
    required this.label,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String label;
  final String title;
  final String imageUrl;

  @override
  List<Object?> get props => [id, label, title, imageUrl];
}

class CategoryPromo extends Equatable {
  const CategoryPromo({
    required this.id,
    required this.category,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String category;
  final String title;
  final String imageUrl;

  @override
  List<Object?> get props => [id, category, title, imageUrl];
}
