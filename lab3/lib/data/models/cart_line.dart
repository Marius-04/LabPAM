import 'package:equatable/equatable.dart';

import 'product.dart';

class CartLine extends Equatable {
  const CartLine({
    required this.product,
    required this.colorName,
    required this.size,
    this.qty = 1,
  });

  final Product product;
  final String colorName;
  final String size;
  final int qty;

  double get total => product.price * qty;

  CartLine copyWith({int? qty}) => CartLine(
    product: product,
    colorName: colorName,
    size: size,
    qty: qty ?? this.qty,
  );

  @override
  List<Object?> get props => [product, colorName, size, qty];
}
