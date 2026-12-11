import 'package:equatable/equatable.dart';

import '../../../domain/entities/product_details.dart';

sealed class ProductDetailsState extends Equatable {
  const ProductDetailsState();

  @override
  List<Object?> get props => [];
}

final class ProductDetailsLoading extends ProductDetailsState {
  const ProductDetailsLoading();
}

final class ProductDetailsError extends ProductDetailsState {
  const ProductDetailsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ProductDetailsLoaded extends ProductDetailsState {
  const ProductDetailsLoaded({
    required this.details,
    this.selectedColorId,
    this.selectedSize,
    this.isDescriptionExpanded = false,
    this.imageIndex = 0,
  });

  final ProductDetails details;
  final String? selectedColorId;
  final String? selectedSize;
  final bool isDescriptionExpanded;
  final int imageIndex;

  String? get selectedColorName => details.colors
      .where((c) => c.id == selectedColorId)
      .map((c) => c.name)
      .firstOrNull;

  bool get canAddToCart {
    if (!details.canAddToCart) return false;
    if (details.sizes.isEmpty) return true;
    final size = selectedSize;
    return size != null && details.isSizeAvailable(size);
  }

  ProductDetailsLoaded copyWith({
    String? selectedColorId,
    String? selectedSize,
    bool? isDescriptionExpanded,
    int? imageIndex,
  }) {
    return ProductDetailsLoaded(
      details: details,
      selectedColorId: selectedColorId ?? this.selectedColorId,
      selectedSize: selectedSize ?? this.selectedSize,
      isDescriptionExpanded:
          isDescriptionExpanded ?? this.isDescriptionExpanded,
      imageIndex: imageIndex ?? this.imageIndex,
    );
  }

  @override
  List<Object?> get props =>
      [details, selectedColorId, selectedSize, isDescriptionExpanded, imageIndex];
}
