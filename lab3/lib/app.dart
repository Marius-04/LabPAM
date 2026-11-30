import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme.dart';
import 'data/repositories/asset_store_repository.dart';
import 'data/repositories/store_repository.dart';
import 'logic/cart/cart_cubit.dart';
import 'logic/favorites/favorites_cubit.dart';
import 'logic/store/store_cubit.dart';
import 'presentation/screens/app_shell.dart';

class GemStoreApp extends StatelessWidget {
  const GemStoreApp({super.key, this.repository});

  /// Can be replaced in tests.
  final StoreRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<StoreCubit>(
          create: (_) =>
              StoreCubit(repository ?? const AssetStoreRepository())..load(),
        ),
        BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit()),
        BlocProvider<CartCubit>(create: (_) => CartCubit()),
      ],
      child: MaterialApp(
        title: 'GemStore',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const AppShell(),
      ),
    );
  }
}
