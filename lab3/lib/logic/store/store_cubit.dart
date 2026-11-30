import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/store_repository.dart';
import 'store_state.dart';

class StoreCubit extends Cubit<StoreState> {
  StoreCubit(this._repository) : super(const StoreState());

  final StoreRepository _repository;

  /// Loads the JSON data asynchronously: Loading -> Success / Empty / Error.
  Future<void> load() async {
    emit(state.copyWith(status: StoreStatus.loading));
    try {
      final data = await _repository.loadStore();
      emit(_apply(state.copyWith(data: data)));
    } catch (e) {
      emit(
        state.copyWith(
          status: StoreStatus.error,
          error: 'Could not load the store data.\n$e',
        ),
      );
    }
  }

  void search(String query) => emit(_apply(state.copyWith(query: query)));

  void setFilter(CollectionFilter filter) =>
      emit(_apply(state.copyWith(filter: filter)));

  void setSort(SortOption sort) => emit(_apply(state.copyWith(sort: sort)));

  void resetFilters() => emit(
    _apply(
      state.copyWith(
        query: '',
        filter: CollectionFilter.all,
        sort: SortOption.featured,
      ),
    ),
  );

  /// Applies search, filter and sort and decides between Success and Empty.
  StoreState _apply(StoreState s) {
    final data = s.data;
    if (data == null) return s;

    final q = s.query.trim().toLowerCase();
    final list = data.products
        .where(
          (p) =>
              s.filter.matches(p) &&
              (q.isEmpty || p.name.toLowerCase().contains(q)),
        )
        .toList();

    switch (s.sort) {
      case SortOption.featured:
        break;
      case SortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAz:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
    }

    return s.copyWith(
      visible: list,
      status: list.isEmpty ? StoreStatus.empty : StoreStatus.success,
    );
  }
}
