import 'product.dart';
import 'product_details.dart';
import 'promo.dart';

/// Everything loaded from `assets/data/gemstore.json`.
class StoreData {
  const StoreData({
    required this.storeName,
    required this.categories,
    required this.heroBanner,
    required this.heroSlides,
    required this.featureProducts,
    required this.newCollection,
    required this.recommendedProducts,
    required this.topCollections,
    required this.categoryPromos,
    required this.products,
    required this.details,
    required this.initialFavoriteIds,
  });

  final String storeName;
  final List<CategoryItem> categories;
  final Promo heroBanner;
  final int heroSlides;
  final List<Product> featureProducts;
  final Promo newCollection;
  final List<Product> recommendedProducts;
  final List<Promo> topCollections;
  final List<Promo> categoryPromos;

  /// All unique products (feature + recommended + similar).
  final List<Product> products;
  final Map<String, ProductDetails> details;
  final Set<String> initialFavoriteIds;

  factory StoreData.fromJson(Map<String, dynamic> json) {
    final home = json['homePage'] as Map<String, dynamic>;
    final page =
        (json['productPage'] as Map<String, dynamic>)['product']
            as Map<String, dynamic>;

    List<Map<String, dynamic>> objects(dynamic value) =>
        (value as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();

    final feature = objects(home['featureProducts'])
        .map((e) => Product.fromJson(e, ProductCollection.feature))
        .toList();
    final recommended = objects(home['recommended'])
        .map((e) => Product.fromJson(e, ProductCollection.recommended))
        .toList();
    final similar = objects(page['similarProducts'])
        .map((e) => Product.fromJson(e, ProductCollection.similar))
        .toList();

    final byId = <String, Product>{};
    for (final p in [...feature, ...recommended, ...similar]) {
      byId.putIfAbsent(p.id, () => p);
    }

    final details = ProductDetails.fromJson(
      page,
      similarIds: similar.map((p) => p.id).toList(),
    );

    final hero = home['heroBanner'] as Map<String, dynamic>;

    return StoreData(
      storeName: home['storeName'] as String,
      categories: objects(home['categories'])
          .map(CategoryItem.fromJson)
          .toList(),
      heroBanner: Promo.fromJson(hero),
      heroSlides: (hero['slides'] as num?)?.toInt() ?? 1,
      featureProducts: feature,
      newCollection: Promo.fromJson(
        home['newCollection'] as Map<String, dynamic>,
      ),
      recommendedProducts: recommended,
      topCollections: objects(home['topCollections'])
          .map(Promo.fromJson)
          .toList(),
      categoryPromos: objects(home['categoryPromos'])
          .map(Promo.fromJson)
          .toList(),
      products: byId.values.toList(),
      details: {details.productId: details},
      initialFavoriteIds: {if (details.isFavorite) details.productId},
    );
  }

  ProductDetails detailsFor(Product product) =>
      details[product.id] ?? ProductDetails.fallback(product);

  /// Products shown in the "Similar Product" section of [product].
  List<Product> similarFor(Product product) {
    final ids = detailsFor(product).similarIds;
    if (ids.isNotEmpty) {
      return products.where((p) => ids.contains(p.id)).toList();
    }
    return products.where((p) => p.id != product.id).take(4).toList();
  }
}
