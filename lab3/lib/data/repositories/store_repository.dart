import 'package:flutter/foundation.dart';

import '../../core/errors/store_exception.dart';
import '../datasources/store_local_data_source.dart';
import '../models/product_details.dart';
import '../models/store_data.dart';

/// Contractul folosit de cubit-uri. Datorita lui, in teste putem inlocui
/// sursa de date cu una falsa.
abstract interface class StoreRepository {
  /// Returneaza datele magazinului (din cache daca sunt deja incarcate).
  Future<StoreData> loadStore();

  /// Sterge cache-ul si porneste o noua incarcare. Daca [simulateError]
  /// este true, incarcarea va esua (util pentru a demonstra starea Error).
  void reload({bool simulateError = false});

  Future<ProductDetails> getProductDetails(String productId);
}

class JsonStoreRepository implements StoreRepository {
  JsonStoreRepository(this._dataSource);

  final StoreLocalDataSource _dataSource;

  StoreData? _cache;
  Future<StoreData>? _pending;

  @override
  Future<StoreData> loadStore() {
    final cached = _cache;
    if (cached != null) return Future.value(cached);
    // Daca mai multe cubit-uri cer datele simultan, fisierul se citeste o data.
    return _pending ??= _track(_fetch());
  }

  @override
  void reload({bool simulateError = false}) {
    _cache = null;
    _pending = _track(simulateError ? _simulatedFailure() : _fetch());
  }

  @override
  Future<ProductDetails> getProductDetails(String productId) async {
    final data = await loadStore();
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final page = data.productPage;
    if (page != null && page.product.id == productId) return page;

    final product =
        data.catalog.where((p) => p.id == productId).firstOrNull;
    if (product == null) {
      throw const StoreException('Product not found.');
    }
    final similar =
        data.catalog.where((p) => p.id != productId).take(4).toList();
    return ProductDetails.basic(product, similarProducts: similar);
  }

  Future<StoreData> _track(Future<StoreData> source) {
    late final Future<StoreData> tracked;
    tracked = source.then(
      (data) {
        if (identical(_pending, tracked)) {
          _cache = data;
          _pending = null;
        }
        return data;
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(_pending, tracked)) _pending = null;
        Error.throwWithStackTrace(error, stackTrace);
      },
    );
    return tracked;
  }

  Future<StoreData> _fetch() async {
    try {
      final json = await _dataSource.loadJson();
      return StoreData.fromJson(json);
    } on StoreException {
      rethrow;
    } on FormatException catch (e) {
      throw StoreException('The data file is invalid: ${e.message}');
    } on FlutterError {
      throw const StoreException('The data file could not be found.');
    } catch (e) {
      throw StoreException('Unexpected error while loading data: $e');
    }
  }

  Future<StoreData> _simulatedFailure() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    throw const StoreException(
        'Could not load the store data (simulated error).');
  }
}
