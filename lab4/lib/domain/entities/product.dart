import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageUrl,
    this.categoryId,
  });

  final String id;
  final String name;
  final double price;
  final String currency;
  final String imageUrl;

  /// `null` daca serverul nu a trimis categoria. Use case-ul GetCatalog
  /// atribuie atunci categoria selectata implicit.
  final String? categoryId;

  Product copyWith({String? categoryId}) => Product(
        id: id,
        name: name,
        price: price,
        currency: currency,
        imageUrl: imageUrl,
        categoryId: categoryId ?? this.categoryId,
      );

  @override
  List<Object?> get props => [id, name, price, currency, imageUrl, categoryId];
}
