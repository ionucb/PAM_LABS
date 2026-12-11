import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.iconUrl,
    this.isSelected = false,
  });

  final String id;
  final String name;
  final String iconUrl;

  /// Categoria selectata implicit (venita de la server).
  final bool isSelected;

  @override
  List<Object?> get props => [id, name, iconUrl, isSelected];
}
