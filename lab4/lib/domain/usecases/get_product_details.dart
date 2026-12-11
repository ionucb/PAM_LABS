import '../../core/error/failures.dart';
import '../../core/result.dart';
import '../entities/product.dart';
import '../entities/product_details.dart';
import '../repositories/store_repository.dart';

/// Returneaza detaliile unui produs.
/// API-ul ofera detalii complete doar pentru un produs (/feed/details).
/// Pentru celelalte, construim detalii simple din datele de la /feed.
class GetProductDetails {
  const GetProductDetails(this._repository);

  final StoreRepository _repository;

  Future<Result<ProductDetails>> call(String productId) async {
    final detailsResult = await _repository.getFeaturedProductDetails();
    final featured = detailsResult.valueOrNull;
    if (featured != null && featured.product.id == productId) {
      return Ok(featured);
    }

    final feedResult = await _repository.getHomeFeed();
    switch (feedResult) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final feed):
        final products = <Product>[
          ...feed.featureProducts,
          ...feed.recommended,
          if (featured != null) featured.product,
          if (featured != null) ...featured.similarProducts,
        ];
        final product = products.where((p) => p.id == productId).firstOrNull;
        if (product == null) {
          return const Err(NotFoundFailure('Product not found.'));
        }
        final seen = <String>{productId};
        final similar = products.where((p) => seen.add(p.id)).take(4).toList();
        return Ok(ProductDetails.basic(product, similarProducts: similar));
    }
  }
}
