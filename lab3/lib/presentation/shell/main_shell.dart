import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/favorites/favorites_cubit.dart';
import '../../logic/navigation/navigation_cubit.dart';
import '../screens/discover/discover_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/home/home_screen.dart';

/// Ecranul principal cu bara de navigare de jos.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, AppTab>(
      builder: (context, tab) {
        return Scaffold(
          body: IndexedStack(
            index: tab.index,
            children: const [
              HomeScreen(),
              DiscoverScreen(),
              FavoritesScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (index) =>
                context.read<NavigationCubit>().goTo(AppTab.values[index]),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.search),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: BlocSelector<FavoritesCubit, FavoritesState, int>(
                  selector: (state) => state.count,
                  builder: (context, count) => Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.favorite_border),
                  ),
                ),
                selectedIcon: const Icon(Icons.favorite),
                label: 'Favorites',
              ),
            ],
          ),
        );
      },
    );
  }
}
