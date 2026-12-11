import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Citeste fisierul JSON inclus in proiect (assets) in mod asincron.
class StoreLocalDataSource {
  StoreLocalDataSource({
    AssetBundle? bundle,
    this.assetPath = 'assets/data/lab_v1.json',
    this.latency = const Duration(milliseconds: 900),
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  /// Intarziere artificiala, ca starea Loading sa fie vizibila
  /// (simuleaza un apel de retea).
  final Duration latency;

  Future<Map<String, dynamic>> loadJson() async {
    await Future<void>.delayed(latency);
    final raw = await _bundle.loadString(assetPath);
    // Decodarea se face intr-un isolate separat, ca sa nu blocheze UI-ul.
    return compute(_decodeJson, raw);
  }
}

Map<String, dynamic> _decodeJson(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('The root of the JSON file must be an object');
  }
  return decoded;
}
