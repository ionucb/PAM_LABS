import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'json_utils.dart';

/// DTO pentru un produs: JSON <-> obiect Dart <-> entitate de domeniu.
class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageUrl,
    this.categoryId,
  });

  /// Deserializare. Accepta atat `imageUrl`, cat si `mainImageUrl`.
  factory ProductModel.fromJson(Json json) => ProductModel(
        id: requireString(json, 'id'),
        name: requireString(json, 'name'),
        price: readDouble(json, 'price'),
        currency: readString(json, 'currency', 'USD'),
        imageUrl: readString(json, 'imageUrl', readString(json, 'mainImageUrl')),
        categoryId: readNullableString(json, 'categoryId'),
      );

  final String id;
  final String name;
  final double price;
  final String currency;
  final String imageUrl;
  final String? categoryId;

  /// Serializare (de ex. pentru a trimite produsul catre un server).
  Json toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'currency': currency,
        'imageUrl': imageUrl,
        if (categoryId != null) 'categoryId': categoryId,
      };

  Product toEntity() => Product(
        id: id,
        name: name,
        price: price,
        currency: currency,
        imageUrl: imageUrl,
        categoryId: categoryId,
      );
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconUrl,
    required this.selected,
  });

  factory CategoryModel.fromJson(Json json) => CategoryModel(
        id: requireString(json, 'id'),
        name: requireString(json, 'name'),
        iconUrl: readString(json, 'iconUrl'),
        selected: readBool(json, 'selected'),
      );

  final String id;
  final String name;
  final String iconUrl;
  final bool selected;

  Json toJson() => {
        'id': id,
        'name': name,
        'selected': selected,
        'iconUrl': iconUrl,
      };

  Category toEntity() =>
      Category(id: id, name: name, iconUrl: iconUrl, isSelected: selected);
}
