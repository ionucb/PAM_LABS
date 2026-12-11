import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/store_exception.dart';
import '../../data/models/product_details.dart';
import '../../data/repositories/store_repository.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._repository, this.productId)
      : super(const ProductDetailsLoading());

  final StoreRepository _repository;
  final String productId;

  Future<void> load() async {
    emit(const ProductDetailsLoading());
    try {
      final details = await _repository.getProductDetails(productId);
      if (isClosed) return;
      emit(ProductDetailsLoaded(
        details: details,
        selectedColorId: details.initialColorId ??
            details.colors.map((c) => c.id).firstOrNull,
        selectedSize: _initialSize(details),
      ));
    } on StoreException catch (e) {
      if (!isClosed) emit(ProductDetailsError(e.message));
    } catch (e) {
      if (!isClosed) emit(ProductDetailsError('Unexpected error: $e'));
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
