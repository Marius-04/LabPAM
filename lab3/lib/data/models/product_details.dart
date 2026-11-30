import 'product.dart';

class ColorOption {
  const ColorOption({
    required this.id,
    required this.name,
    required this.value,
  });

  final String id;
  final String name;

  /// ARGB value, ready for `Color(value)`.
  final int value;

  factory ColorOption.fromJson(Map<String, dynamic> json) {
    final hex = (json['value'] as String).replaceFirst('#', '');
    return ColorOption(
      id: json['id'] as String,
      name: json['name'] as String,
      value: int.parse('FF$hex', radix: 16),
    );
  }
}

class RatingBreakdown {
  const RatingBreakdown({required this.stars, required this.percentage});

  final int stars;
  final int percentage;

  factory RatingBreakdown.fromJson(Map<String, dynamic> json) {
    return RatingBreakdown(
      stars: (json['stars'] as num).toInt(),
      percentage: (json['percentage'] as num).toInt(),
    );
  }
}

class ProductReview {
  const ProductReview({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.rating,
    required this.createdAtLabel,
    required this.text,
  });

  final String id;
  final String author;
  final String avatarUrl;
  final double rating;
  final String createdAtLabel;
  final String text;

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      id: json['id'] as String,
      author: json['author'] as String,
      avatarUrl: json['avatarUrl'] as String,
      rating: (json['rating'] as num).toDouble(),
      createdAtLabel: json['createdAtLabel'] as String,
      text: json['text'] as String,
    );
  }
}

class ProductDetails {
  const ProductDetails({
    required this.productId,
    required this.description,
    required this.gallery,
    required this.rating,
    required this.ratingCount,
    required this.reviewCount,
    required this.colors,
    required this.defaultColorIndex,
    required this.sizes,
    required this.defaultSize,
    required this.sizeAvailability,
    required this.breakdown,
    required this.reviews,
    required this.similarIds,
    required this.canAddToCart,
    required this.isFavorite,
  });

  final String productId;
  final String description;
  final List<String> gallery;
  final double rating;
  final int ratingCount;
  final int reviewCount;
  final List<ColorOption> colors;
  final int defaultColorIndex;
  final List<String> sizes;
  final String defaultSize;
  final Map<String, bool> sizeAvailability;
  final List<RatingBreakdown> breakdown;
  final List<ProductReview> reviews;
  final List<String> similarIds;
  final bool canAddToCart;
  final bool isFavorite;

  bool isSizeAvailable(String size) => sizeAvailability[size] ?? true;

  factory ProductDetails.fromJson(
    Map<String, dynamic> json, {
    required List<String> similarIds,
  }) {
    final actions = json['actions'] as Map<String, dynamic>;
    final colors = (json['availableColors'] as List<dynamic>)
        .map((e) => ColorOption.fromJson(e as Map<String, dynamic>))
        .toList();
    final selectedColorId = json['selectedColor'] as String?;
    final colorIndex = colors.indexWhere((c) => c.id == selectedColorId);

    return ProductDetails(
      productId: json['id'] as String,
      description: json['description'] as String,
      gallery: (json['galleryImageUrls'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      rating: (json['rating'] as num).toDouble(),
      ratingCount: (json['ratingCount'] as num).toInt(),
      reviewCount: (json['reviewCount'] as num).toInt(),
      colors: colors,
      defaultColorIndex: colorIndex < 0 ? 0 : colorIndex,
      sizes: (json['availableSizes'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      defaultSize: json['selectedSize'] as String,
      sizeAvailability: (json['sizeAvailability'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value as bool),
      ),
      breakdown: (json['ratingBreakdown'] as List<dynamic>)
          .map((e) => RatingBreakdown.fromJson(e as Map<String, dynamic>))
          .toList(),
      reviews: (json['reviews'] as List<dynamic>)
          .map((e) => ProductReview.fromJson(e as Map<String, dynamic>))
          .toList(),
      similarIds: similarIds,
      canAddToCart: (actions['canAddToCart'] as bool?) ?? true,
      isFavorite: (actions['isFavorite'] as bool?) ?? false,
    );
  }

  /// Used for products that have no detailed entry in the JSON file.
  factory ProductDetails.fallback(Product product) {
    return ProductDetails(
      productId: product.id,
      description:
          'A comfortable, versatile piece from the GemStore collection. '
          'Easy to style and made to last.',
      gallery: [product.imageUrl],
      rating: 0,
      ratingCount: 0,
      reviewCount: 0,
      colors: const [
        ColorOption(id: 'black', name: 'Black', value: 0xFF2F2F2F),
        ColorOption(id: 'beige', name: 'Beige', value: 0xFFE9C5AC),
      ],
      defaultColorIndex: 0,
      sizes: const ['S', 'M', 'L'],
      defaultSize: 'M',
      sizeAvailability: const {'S': true, 'M': true, 'L': true},
      breakdown: const [],
      reviews: const [],
      similarIds: const [],
      canAddToCart: true,
      isFavorite: false,
    );
  }
}
