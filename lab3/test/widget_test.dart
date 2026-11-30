import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore_lab3/data/models/store_data.dart';
import 'package:gemstore_lab3/data/repositories/store_repository.dart';
import 'package:gemstore_lab3/logic/cart/cart_cubit.dart';
import 'package:gemstore_lab3/logic/favorites/favorites_cubit.dart';
import 'package:gemstore_lab3/logic/store/store_cubit.dart';
import 'package:gemstore_lab3/logic/store/store_state.dart';

class _FileRepository implements StoreRepository {
  @override
  Future<StoreData> loadStore() async {
    final raw = File('assets/data/gemstore.json').readAsStringSync();
    return StoreData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

class _FailingRepository implements StoreRepository {
  @override
  Future<StoreData> loadStore() async => throw Exception('boom');
}

void main() {
  group('StoreCubit', () {
    test('starts in loading and ends in success', () async {
      final cubit = StoreCubit(_FileRepository());
      expect(cubit.state.status, StoreStatus.loading);
      await cubit.load();
      expect(cubit.state.status, StoreStatus.success);
      expect(cubit.state.visible.length, 8);
    });

    test('emits error when loading fails', () async {
      final cubit = StoreCubit(_FailingRepository());
      await cubit.load();
      expect(cubit.state.status, StoreStatus.error);
      expect(cubit.state.error, isNotNull);
    });

    test('search, empty state and reset', () async {
      final cubit = StoreCubit(_FileRepository());
      await cubit.load();
      cubit.search('hoodie');
      expect(cubit.state.visible.length, 2);
      cubit.search('zzz');
      expect(cubit.state.status, StoreStatus.empty);
      cubit.resetFilters();
      expect(cubit.state.status, StoreStatus.success);
      expect(cubit.state.visible.length, 8);
    });

    test('filter and sort', () async {
      final cubit = StoreCubit(_FileRepository());
      await cubit.load();
      cubit.setFilter(CollectionFilter.recommended);
      expect(cubit.state.visible.length, 2);
      cubit.setFilter(CollectionFilter.all);
      cubit.setSort(SortOption.priceHigh);
      expect(cubit.state.visible.first.name, 'Sportwear Set');
      cubit.setSort(SortOption.priceLow);
      expect(cubit.state.visible.first.name, 'White fashion hoodie');
    });
  });

  group('FavoritesCubit', () {
    test('seed once and toggle', () {
      final cubit = FavoritesCubit();
      cubit.seed({'p003'});
      cubit.seed({'p001'});
      expect(cubit.state, {'p003'});
      cubit.toggle('p001');
      expect(cubit.state.length, 2);
      cubit.toggle('p001');
      expect(cubit.state.length, 1);
    });
  });

  group('CartCubit', () {
    test('add, merge, decrement and total', () async {
      final store = StoreCubit(_FileRepository());
      await store.load();
      final product = store.state.visible.first;
      final cart = CartCubit();
      cart.add(product, colorName: 'Black', size: 'M');
      cart.add(product, colorName: 'Black', size: 'M');
      expect(cart.state.length, 1);
      expect(CartCubit.countOf(cart.state), 2);
      cart.decrement(cart.state.first);
      cart.decrement(cart.state.first);
      expect(cart.state, isEmpty);
    });
  });
}
