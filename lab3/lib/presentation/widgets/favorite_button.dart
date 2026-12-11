import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../logic/favorites/favorites_cubit.dart';

/// Buton "inima" care adauga / elimina produsul din favorite.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId, this.size = 18});

  final String productId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavoritesCubit, FavoritesState, bool>(
      selector: (state) => state.contains(productId),
      builder: (context, isFavorite) {
        return Material(
          color: AppColors.translucentWhite,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.read<FavoritesCubit>().toggle(productId),
            child: Tooltip(
              message:
                  isFavorite ? 'Remove from favorites' : 'Add to favorites',
              child: Padding(
                padding: EdgeInsets.all(size / 3),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFavorite),
                    size: size,
                    color: isFavorite ? AppColors.danger : AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
