import 'package:flutter/material.dart';

import 'app.dart';
import 'data/datasources/store_local_data_source.dart';
import 'data/repositories/store_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = JsonStoreRepository(StoreLocalDataSource());
  runApp(GemStoreApp(repository: repository));
}
