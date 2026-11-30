import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/favorites/favorites_cubit.dart';

/// Heart button connected to [FavoritesCubit].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.productId,
    this.size = 34,
    this.iconSize = 18,
  });

  final String productId;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, Set<String>>(
      builder: (context, favorites) {
        final isFavorite = favorites.contains(productId);
        return GestureDetector(
          onTap: () => context.read<FavoritesCubit>().toggle(productId),
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 6)],
            ),
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              size: iconSize,
              color: Colors.redAccent,
            ),
          ),
        );
      },
    );
  }
}
