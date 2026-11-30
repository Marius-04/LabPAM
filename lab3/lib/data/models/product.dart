import 'package:equatable/equatable.dart';

/// The JSON section a product comes from (used for filtering in the shop).
enum ProductCollection {
  feature('Feature'),
  recommended('Recommended'),
  similar('Similar');

  const ProductCollection(this.label);
  final String label;
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.imageUrl,
    required this.collection,
  });

  final String id;
  final String name;
  final double price;
  final String currency;
  final String imageUrl;
  final ProductCollection collection;

  factory Product.fromJson(
    Map<String, dynamic> json,
    ProductCollection collection,
  ) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String,
      imageUrl: json['imageUrl'] as String,
      collection: collection,
    );
  }

  String get priceLabel {
    final symbol = currency == 'USD' ? '\$' : '$currency ';
    return '$symbol${price.toStringAsFixed(2)}';
  }

  @override
  List<Object?> get props => [id, name, price, currency, imageUrl, collection];
}
