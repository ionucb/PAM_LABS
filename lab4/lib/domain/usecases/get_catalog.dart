import '../../core/result.dart';
import '../entities/catalog.dart';
import '../entities/product.dart';
import '../repositories/store_repository.dart';

/// Construieste catalogul din ambele endpoint-uri, apelate in paralel:
/// produsele din /feed + produsul si produsele similare din /feed/details.
class GetCatalog {
  const GetCatalog(this._repository);

  final StoreRepository _repository;

  Future<Result<Catalog>> call({bool forceRefresh = false}) async {
    // Cele doua cereri HTTP pornesc simultan.
    final feedFuture = _repository.getHomeFeed(forceRefresh: forceRefresh);
    final detailsFuture =
        _repository.getFeaturedProductDetails(forceRefresh: forceRefresh);
    final feedResult = await feedFuture;
    final detailsResult = await detailsFuture;

    switch (feedResult) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final feed):
        // /feed/details este optional pentru catalog: daca esueaza,
        // afisam totusi produsele din /feed.
        final details = detailsResult.valueOrNull;
        final defaultCategoryId = feed.defaultCategoryId;

        final byId = <String, Product>{};
        for (final product in [
          ...feed.featureProducts,
          ...feed.recommended,
          if (details != null) details.product,
          if (details != null) ...details.similarProducts,
        ]) {
          byId.putIfAbsent(
            product.id,
            () => product.categoryId == null && defaultCategoryId != null
                ? product.copyWith(categoryId: defaultCategoryId)
                : product,
          );
        }

        return Ok(Catalog(
          products: List.unmodifiable(byId.values),
          categories: feed.categories,
          initialCategoryId: defaultCategoryId,
          initialFavoriteIds: {
            if (details != null && details.isFavorite) details.product.id,
          },
        ));
    }
  }
}
