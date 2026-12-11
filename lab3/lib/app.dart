import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/store_repository.dart';
import 'logic/catalog/catalog_cubit.dart';
import 'logic/favorites/favorites_cubit.dart';
import 'logic/home/home_cubit.dart';
import 'logic/navigation/navigation_cubit.dart';
import 'presentation/shell/main_shell.dart';

class GemStoreApp extends StatelessWidget {
  const GemStoreApp({super.key, required this.repository});

  final StoreRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<StoreRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(
            lazy: false,
            create: (_) => HomeCubit(repository)..load(),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => CatalogCubit(repository)..load(),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => FavoritesCubit(repository)..init(),
          ),
        ],
        child: MaterialApp(
          title: 'GemStore',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const MainShell(),
        ),
      ),
    );
  }
}
