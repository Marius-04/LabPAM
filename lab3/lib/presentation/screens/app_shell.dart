import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_line.dart';
import '../../logic/cart/cart_cubit.dart';
import '../../logic/favorites/favorites_cubit.dart';
import '../../logic/store/store_cubit.dart';
import '../../logic/store/store_state.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';

/// Bottom navigation: Home, Shop, Favorites, Cart.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _goToShop() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    return BlocListener<StoreCubit, StoreState>(
      // When the JSON is loaded for the first time, apply initial favorites.
      listenWhen: (previous, current) =>
          previous.data == null && current.data != null,
      listener: (context, state) {
        context.read<FavoritesCubit>().seed(state.data!.initialFavoriteIds);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenShop: _goToShop),
            const CatalogScreen(),
            const FavoritesScreen(),
            const CartScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view),
              label: 'Shop',
            ),
            NavigationDestination(
              icon: BlocBuilder<FavoritesCubit, Set<String>>(
                builder: (context, favorites) => Badge(
                  isLabelVisible: favorites.isNotEmpty,
                  label: Text('${favorites.length}'),
                  child: const Icon(Icons.favorite_border),
                ),
              ),
              selectedIcon: const Icon(Icons.favorite),
              label: 'Favorites',
            ),
            NavigationDestination(
              icon: BlocBuilder<CartCubit, List<CartLine>>(
                builder: (context, lines) {
                  final count = CartCubit.countOf(lines);
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  );
                },
              ),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: 'Cart',
            ),
          ],
        ),
      ),
    );
  }
}
