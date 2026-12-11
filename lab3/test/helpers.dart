import 'dart:convert';
import 'dart:io';

import 'package:gemstore/core/errors/store_exception.dart';
import 'package:gemstore/data/models/product_details.dart';
import 'package:gemstore/data/models/store_data.dart';
import 'package:gemstore/data/repositories/store_repository.dart';

/// Citeste fisierul JSON real din proiect.
StoreData loadRealStoreData() {
  final raw = File('assets/data/lab_v1.json').readAsStringSync();
  return StoreData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

class FakeStoreRepository implements StoreRepository {
  FakeStoreRepository(this.data);

  final StoreData data;

  @override
  Future<StoreData> loadStore() async => data;

  @override
  void reload({bool simulateError = false}) {}

  @override
  Future<ProductDetails> getProductDetails(String productId) async {
    final page = data.productPage;
    if (page != null && page.product.id == productId) return page;
    return ProductDetails.basic(
        data.catalog.firstWhere((p) => p.id == productId));
  }
}

class FailingStoreRepository implements StoreRepository {
  @override
  Future<StoreData> loadStore() async =>
      throw const StoreException('Test error');

  @override
  void reload({bool simulateError = false}) {}

  @override
  Future<ProductDetails> getProductDetails(String productId) async =>
      throw const StoreException('Test error');
}
