/// A banner-like block: hero banner, new collection, top collections and
/// category promos all share the same shape.
class Promo {
  const Promo({
    required this.id,
    required this.label,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String label;
  final String title;
  final String imageUrl;

  factory Promo.fromJson(Map<String, dynamic> json) {
    return Promo(
      id: (json['id'] as String?) ?? '',
      label:
          (json['label'] as String?) ??
          (json['category'] as String?) ??
          (json['action'] as String?) ??
          '',
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }
}

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.selected,
  });

  final String id;
  final String name;
  final bool selected;

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      selected: (json['selected'] as bool?) ?? false,
    );
  }
}
