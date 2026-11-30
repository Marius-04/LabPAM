import 'package:equatable/equatable.dart';

import '../../data/models/product.dart';
import '../../data/models/store_data.dart';

enum StoreStatus { loading, success, empty, error }

enum SortOption {
  featured('Featured'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  nameAz('Name: A to Z');

  const SortOption(this.label);
  final String label;
}

enum CollectionFilter {
  all('All'),
  feature('Feature'),
  recommended('Recommended'),
  similar('Similar');

  const CollectionFilter(this.label);
  final String label;

  bool matches(Product product) {
    switch (this) {
      case CollectionFilter.all:
        return true;
      case CollectionFilter.feature:
        return product.collection == ProductCollection.feature;
      case CollectionFilter.recommended:
        return product.collection == ProductCollection.recommended;
      case CollectionFilter.similar:
        return product.collection == ProductCollection.similar;
    }
  }
}

class StoreState extends Equatable {
  const StoreState({
    this.status = StoreStatus.loading,
    this.data,
    this.query = '',
    this.filter = CollectionFilter.all,
    this.sort = SortOption.featured,
    this.visible = const <Product>[],
    this.error,
  });

  final StoreStatus status;
  final StoreData? data;
  final String query;
  final CollectionFilter filter;
  final SortOption sort;

  /// Products after search + filter + sort have been applied.
  final List<Product> visible;
  final String? error;

  /// Note: [error] is cleared unless it is passed again.
  StoreState copyWith({
    StoreStatus? status,
    StoreData? data,
    String? query,
    CollectionFilter? filter,
    SortOption? sort,
    List<Product>? visible,
    String? error,
  }) {
    return StoreState(
      status: status ?? this.status,
      data: data ?? this.data,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      visible: visible ?? this.visible,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    status,
    data,
    query,
    filter,
    sort,
    visible,
    error,
  ];
}
