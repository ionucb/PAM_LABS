import 'package:equatable/equatable.dart';

import 'json_utils.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.iconUrl,
    this.isSelected = false,
  });

  factory Category.fromJson(Json json) => Category(
        id: requireString(json, 'id'),
        name: requireString(json, 'name'),
        iconUrl: readString(json, 'iconUrl'),
        isSelected: readBool(json, 'selected'),
      );

  final String id;
  final String name;
  final String iconUrl;

  /// Categoria marcata ca selectata implicit in JSON.
  final bool isSelected;

  @override
  List<Object?> get props => [id, name, iconUrl, isSelected];
}
