import 'package:flutter/material.dart';

import '../../data/models/product.dart';
import '../screens/product_details_screen.dart';
import 'favorite_button.dart';
import 'net_image.dart';

void openProductDetails(BuildContext context, Product product) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailsScreen(product: product),
    ),
  );
}

/// Vertical product card (image + name + price + favorite button).
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.imageHeight,
  });

  final Product product;
  final double? width;

  /// When null the image expands to fill the available height (grid cells).
  final double? imageHeight;

  @override
  Widget build(BuildContext context) {
    final image = Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: NetImage(product.imageUrl, alignment: Alignment.topCenter),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: FavoriteButton(productId: product.id, size: 30, iconSize: 16),
        ),
      ],
    );

    return GestureDetector(
      onTap: () => openProductDetails(context, product),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageHeight == null)
              Expanded(child: image)
            else
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: image,
              ),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              product.priceLabel,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact horizontal tile used in the "Recommended" section.
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, this.width = 200});

  final Product product;
  final double width;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openProductDetails(context, product),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 56,
                height: 64,
                child: NetImage(product.imageUrl),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.priceLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
