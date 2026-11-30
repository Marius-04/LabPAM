import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../data/models/product.dart';
import '../../data/models/product_details.dart';
import '../../logic/cart/cart_cubit.dart';
import '../../logic/store/store_cubit.dart';
import '../widgets/favorite_button.dart';
import '../widgets/net_image.dart';
import '../widgets/product_card.dart';
import '../widgets/star_row.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _pageController = PageController();
  int _imageIndex = 0;
  int? _colorIndex;
  String? _size;
  bool _descriptionOpen = true;
  bool _readMore = false;
  bool _reviewsOpen = true;
  bool _similarOpen = true;

  Product get product => widget.product;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _addToCart(ProductDetails details, int colorIndex, String size) {
    context.read<CartCubit>().add(
      product,
      colorName: details.colors[colorIndex].name,
      size: size,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('${product.name} added to cart'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final storeData = context.read<StoreCubit>().state.data;
    final details =
        storeData?.detailsFor(product) ?? ProductDetails.fallback(product);
    final similar = storeData?.similarFor(product) ?? const <Product>[];
    final colorIndex = _colorIndex ?? details.defaultColorIndex;
    final size = _size ?? details.defaultSize;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _gallery(context, details),
            Transform.translate(
              offset: const Offset(0, -26),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: _info(details, similar, colorIndex, size),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: details.canAddToCart ? kDark : Colors.grey,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: details.canAddToCart
              ? () => _addToCart(details, colorIndex, size)
              : null,
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(
                      details.canAddToCart ? 'Add To Cart' : 'Unavailable',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- gallery

  Widget _gallery(BuildContext context, ProductDetails details) {
    final top = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: details.gallery.length,
              onPageChanged: (i) => setState(() => _imageIndex = i),
              itemBuilder: (_, i) =>
                  NetImage(details.gallery[i], alignment: Alignment.topCenter),
            ),
          ),
          Positioned(
            top: top + 8,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x1A000000), blurRadius: 6),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 16,
                  color: kDark,
                ),
              ),
            ),
          ),
          Positioned(
            top: top + 8,
            right: 16,
            child: FavoriteButton(productId: product.id, size: 38),
          ),
          if (details.gallery.length > 1)
            Positioned(
              bottom: 38,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  details.gallery.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _imageIndex ? Colors.white : Colors.white54,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------- info

  Widget _info(
    ProductDetails details,
    List<Product> similar,
    int colorIndex,
    String size,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                product.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              product.priceLabel,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            StarRow(filled: details.rating.round(), size: 20),
            const SizedBox(width: 6),
            Text(
              '(${details.ratingCount})',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const Divider(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _colorPicker(details, colorIndex)),
            Expanded(child: _sizePicker(details, size)),
          ],
        ),
        const Divider(height: 28),
        _section(
          title: 'Description',
          open: _descriptionOpen,
          onToggle: () => setState(() => _descriptionOpen = !_descriptionOpen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details.description,
                maxLines: _readMore ? null : 4,
                overflow: _readMore
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () => setState(() => _readMore = !_readMore),
                child: Text(
                  _readMore ? 'Read less' : 'Read more',
                  style: const TextStyle(
                    fontSize: 12,
                    color: kGreen,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
        _section(
          title: 'Reviews',
          open: _reviewsOpen,
          onToggle: () => setState(() => _reviewsOpen = !_reviewsOpen),
          child: _reviews(details),
        ),
        _section(
          title: 'Similar Product',
          open: _similarOpen,
          onToggle: () => setState(() => _similarOpen = !_similarOpen),
          child: SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: similar.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => ProductCard(
                product: similar[i],
                width: 100,
                imageHeight: 132,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _section({
    required String title,
    required bool open,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 16),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(width: double.infinity, child: child),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  Widget _colorPicker(ProductDetails details, int selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Color', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: [
            for (var i = 0; i < details.colors.length; i++)
              GestureDetector(
                onTap: () => setState(() => _colorIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == selected
                          ? Colors.black26
                          : Colors.transparent,
                    ),
                  ),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(details.colors[i].value),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _sizePicker(ProductDetails details, String selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Size', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: [
            for (final s in details.sizes)
              GestureDetector(
                // Sizes marked unavailable in the JSON cannot be selected.
                onTap: details.isSizeAvailable(s)
                    ? () => setState(() => _size = s)
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: s == selected ? const Color(0xFF555555) : kGrey,
                  ),
                  child: Text(
                    s,
                    style: TextStyle(
                      fontSize: 12,
                      color: s == selected
                          ? Colors.white
                          : details.isSizeAvailable(s)
                          ? Colors.black54
                          : Colors.black26,
                      decoration: details.isSizeAvailable(s)
                          ? TextDecoration.none
                          : TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _reviews(ProductDetails details) {
    if (details.reviews.isEmpty && details.reviewCount == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No reviews yet',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              details.rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'OUT OF 5',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StarRow(filled: details.rating.round(), size: 18),
                const SizedBox(height: 2),
                Text(
                  '${details.ratingCount} ratings',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final row in details.breakdown)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text('${row.stars}', style: const TextStyle(fontSize: 11)),
                const SizedBox(width: 4),
                const Icon(Icons.star_rounded, size: 12, color: kGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: row.percentage / 100,
                      minHeight: 5,
                      backgroundColor: kGrey,
                      valueColor: const AlwaysStoppedAnimation<Color>(kGreen),
                    ),
                  ),
                ),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${row.percentage}%',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          '${details.reviewCount} Reviews',
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        const SizedBox(height: 14),
        for (final review in details.reviews) _reviewTile(review),
      ],
    );
  }

  Widget _reviewTile(ProductReview review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: NetImage(review.avatarUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.author,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    StarRow(filled: review.rating.round(), size: 12),
                  ],
                ),
              ),
              Text(
                review.createdAtLabel,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.text,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
