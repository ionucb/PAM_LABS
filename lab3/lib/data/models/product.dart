import 'package:equatable/equatable.dart';

import 'json_utils.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageUrl,
    required this.categoryId,
  });

  /// [defaultCategoryId] se foloseste cand produsul nu are camp `categoryId`
  /// in JSON (in fisierul lab_v1.json toate produsele apartin categoriei
  /// selectate implicit, adica "women").
  factory Product.fromJson(Json json, {required String defaultCategoryId}) {
    return Product(
      id: requireString(json, 'id'),
      name: requireString(json, 'name'),
      price: readDouble(json, 'price'),
      currency: readString(json, 'currency', 'USD'),
      imageUrl: readString(json, 'imageUrl', readString(json, 'mainImageUrl')),
      categoryId: readString(json, 'categoryId', defaultCategoryId),
    );
  }

  final String id;
  final String name;
  final double price;
  final String currency;
  final String imageUrl;
  final String categoryId;

  @override
  List<Object?> get props => [id, name, price, currency, imageUrl, categoryId];
}
