import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_line.dart';
import '../../data/models/product.dart';

class CartCubit extends Cubit<List<CartLine>> {
  CartCubit() : super(const <CartLine>[]);

  void add(Product product, {required String colorName, required String size}) {
    final lines = List<CartLine>.of(state);
    final i = lines.indexWhere(
      (l) =>
          l.product.id == product.id &&
          l.colorName == colorName &&
          l.size == size,
    );
    if (i >= 0) {
      lines[i] = lines[i].copyWith(qty: lines[i].qty + 1);
    } else {
      lines.add(CartLine(product: product, colorName: colorName, size: size));
    }
    emit(lines);
  }

  void increment(CartLine line) => _setQty(line, line.qty + 1);

  /// Decrementing a quantity of 1 removes the line.
  void decrement(CartLine line) => _setQty(line, line.qty - 1);

  void remove(CartLine line) => _setQty(line, 0);

  void clear() => emit(const <CartLine>[]);

  void _setQty(CartLine line, int qty) {
    final lines = <CartLine>[];
    for (final l in state) {
      if (l == line) {
        if (qty > 0) lines.add(l.copyWith(qty: qty));
      } else {
        lines.add(l);
      }
    }
    emit(lines);
  }

  static int countOf(List<CartLine> lines) =>
      lines.fold<int>(0, (sum, l) => sum + l.qty);

  static double totalOf(List<CartLine> lines) =>
      lines.fold<double>(0, (sum, l) => sum + l.total);
}
