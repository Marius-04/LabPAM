import 'package:flutter_bloc/flutter_bloc.dart';

/// State = set of favorite product ids.
class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(const <String>{});

  bool _seeded = false;

  /// Applies the initial favorites from the JSON file (only once).
  void seed(Iterable<String> ids) {
    if (_seeded) return;
    _seeded = true;
    emit(<String>{...state, ...ids});
  }

  void toggle(String productId) {
    final next = Set<String>.of(state);
    if (!next.remove(productId)) next.add(productId);
    emit(next);
  }
}
