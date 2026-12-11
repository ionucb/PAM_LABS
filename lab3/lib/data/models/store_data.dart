import 'home_data.dart';
import 'json_utils.dart';
import 'product.dart';
import 'product_details.dart';

/// Radacina fisierului JSON.
class StoreData {
  StoreData({required this.home, this.productPage});

  factory StoreData.fromJson(Json json) {
    final homeJson = readObject(json, 'homePage');
    if (homeJson == null) {
      throw const FormatException('Missing "homePage" object');
    }
    final home = HomeData.fromJson(homeJson);
    final productJson = readObject(readObject(json, 'productPage') ?? {}, 'product');

    return StoreData(
      home: home,
      productPage: productJson == null
          ? null
          : ProductDetails.fromJson(
              productJson,
              defaultCategoryId: HomeData.defaultCategoryIdOf(home.categories),
            ),
    );
  }

  final HomeData home;
  final ProductDetails? productPage;

  /// Toate produsele unice din fisier (feature + recommended + pagina de
  /// produs + produse similare). Aceasta este lista folosita in catalog.
  late final List<Product> catalog = _buildCatalog();

  List<Product> _buildCatalog() {
    final byId = <String, Product>{};
    final page = productPage;
    for (final product in [
      ...home.featureProducts,
      ...home.recommended,
      if (page != null) page.product,
      if (page != null) ...page.similarProducts,
    ]) {
      byId.putIfAbsent(product.id, () => product);
    }
    return List.unmodifiable(byId.values);
  }
}
