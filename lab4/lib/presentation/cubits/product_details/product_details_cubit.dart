import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../../domain/entities/product_details.dart';
import '../../../domain/usecases/get_product_details.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._getProductDetails, this.productId)
      : super(const ProductDetailsLoading());

  final GetProductDetails _getProductDetails;
  final String productId;

  Future<void> load() async {
    emit(const ProductDetailsLoading());
    final result = await _getProductDetails(productId);
    if (isClosed) return;
    switch (result) {
      case Ok(value: final details):
        emit(ProductDetailsLoaded(
          details: details,
          selectedColorId: details.initialColorId ??
              details.colors.map((c) => c.id).firstOrNull,
          selectedSize: _initialSize(details),
        ));
      case Err(:final failure):
        emit(ProductDetailsError(failure.message));
    }
  }

  void selectColor(String colorId) {
    final current = state;
    if (current is ProductDetailsLoaded) {
      emit(current.copyWith(selectedColorId: colorId));
    }
  }

  void selectSize(String size) {
    final current = state;
    if (current is ProductDetailsLoaded && current.details.isSizeAvailable(size)) {
      emit(current.copyWith(selectedSize: size));
    }
  }

  void toggleDescription() {
    final current = state;
    if (current is ProductDetailsLoaded) {
      emit(current.copyWith(
          isDescriptionExpanded: !current.isDescriptionExpanded));
    }
  }

  void showImage(int index) {
    final current = state;
    if (current is ProductDetailsLoaded) {
      emit(current.copyWith(imageIndex: index));
    }
  }

  static String? _initialSize(ProductDetails details) {
    final fromJson = details.initialSize;
    if (fromJson != null && details.isSizeAvailable(fromJson)) return fromJson;
    return details.sizes.where(details.isSizeAvailable).firstOrNull;
  }
}
