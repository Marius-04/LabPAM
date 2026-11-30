import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../logic/favorites/favorites_cubit.dart';
import '../../logic/store/store_cubit.dart';
import '../../logic/store/store_state.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<FavoritesCubit, Set<String>>(
        builder: (context, favorites) {
          return BlocBuilder<StoreCubit, StoreState>(
            builder: (context, state) {
              final data = state.data;
              if (data == null) {
                if (state.status == StoreStatus.error) {
                  return ErrorView(
                    message: state.error ?? 'Something went wrong.',
                    onRetry: () => context.read<StoreCubit>().load(),
                  );
                }
                return const LoadingView();
              }
              final List<Product> items = data.products
                  .where((p) => favorites.contains(p.id))
                  .toList();
              if (items.isEmpty) {
                return const EmptyView(
                  icon: Icons.favorite_border,
                  title: 'No favorites yet',
                  subtitle: 'Tap the heart on a product to save it here.',
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.62,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) => ProductCard(product: items[i]),
              );
            },
          );
        },
      ),
    );
  }
}
