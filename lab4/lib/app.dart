import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'domain/usecases/get_product_details.dart';
import 'injection.dart';
import 'presentation/cubits/catalog/catalog_cubit.dart';
import 'presentation/cubits/favorites/favorites_cubit.dart';
import 'presentation/cubits/home/home_cubit.dart';
import 'presentation/cubits/navigation/navigation_cubit.dart';
import 'presentation/shell/main_shell.dart';

class GemStoreApp extends StatelessWidget {
  const GemStoreApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    // Use case-ul pentru detalii este folosit de ecranele deschise ulterior.
    return RepositoryProvider<GetProductDetails>.value(
      value: dependencies.getProductDetails,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(
            lazy: false,
            create: (_) => HomeCubit(dependencies.getHomeFeed)..load(),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => CatalogCubit(dependencies.getCatalog)..load(),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => FavoritesCubit(dependencies.getCatalog)..init(),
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
