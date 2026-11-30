import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../data/models/promo.dart';
import '../../data/models/store_data.dart';
import '../../logic/store/store_cubit.dart';
import '../../logic/store/store_state.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_card.dart';
import '../widgets/section_header.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenShop});

  /// Switches to the Shop tab.
  final VoidCallback onOpenShop;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _categoryId;

  static IconData _iconFor(String id) {
    switch (id) {
      case 'women':
        return Icons.female;
      case 'men':
        return Icons.male;
      case 'accessories':
        return Icons.watch_outlined;
      case 'beauty':
        return Icons.brush_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  void _showAll(CollectionFilter filter) {
    context.read<StoreCubit>().setFilter(filter);
    widget.onOpenShop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreCubit, StoreState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.data?.storeName ?? 'GemStore',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          body: _body(context, state),
        );
      },
    );
  }

  Widget _body(BuildContext context, StoreState state) {
    if (state.status == StoreStatus.error) {
      return ErrorView(
        message: state.error ?? 'Something went wrong.',
        onRetry: () => context.read<StoreCubit>().load(),
      );
    }
    final data = state.data;
    if (data == null) {
      return const LoadingView(message: 'Loading store...');
    }

    return RefreshIndicator(
      onRefresh: () => context.read<StoreCubit>().load(),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _categories(data),
          _hero(data),
          SectionHeader(
            title: 'Feature Products',
            onShowAll: () => _showAll(CollectionFilter.feature),
          ),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: data.featureProducts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) => ProductCard(
                product: data.featureProducts[i],
                width: 130,
                imageHeight: 170,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: PromoCard(
              promo: data.newCollection,
              height: 140,
              titleSize: 20,
              onTap: () => _showAll(CollectionFilter.all),
            ),
          ),
          SectionHeader(
            title: 'Recommended',
            onShowAll: () => _showAll(CollectionFilter.recommended),
          ),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              itemCount: data.recommendedProducts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) =>
                  ProductTile(product: data.recommendedProducts[i]),
            ),
          ),
          SectionHeader(
            title: 'Top Collection',
            onShowAll: () => _showAll(CollectionFilter.all),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                for (final promo in data.topCollections) ...[
                  PromoCard(
                    promo: promo,
                    height: 130,
                    onTap: () => _showAll(CollectionFilter.all),
                  ),
                  const SizedBox(height: 14),
                ],
                _promoRow(data.categoryPromos),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories(StoreData data) {
    final selectedId =
        _categoryId ??
        data.categories
            .firstWhere((c) => c.selected, orElse: () => data.categories.first)
            .id;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          for (final c in data.categories)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _categoryId = c.id),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.id == selectedId ? kDark : kGrey,
                      ),
                      child: Icon(
                        _iconFor(c.id),
                        size: 22,
                        color: c.id == selectedId ? Colors.white : kDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      c.name,
                      style: TextStyle(
                        fontSize: 11,
                        color: c.id == selectedId ? kDark : Colors.grey,
                        fontWeight: c.id == selectedId
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _hero(StoreData data) {
    final hero = data.heroBanner;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 170,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetHeroImage(url: hero.imageUrl),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xAA000000), Color(0x00000000)],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                top: 20,
                width: 170,
                child: Text(
                  hero.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 28,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: kDark,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => _showAll(CollectionFilter.all),
                  child: Text(hero.label.isEmpty ? 'Shop now' : hero.label),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    data.heroSlides,
                    (i) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? Colors.white : Colors.white54,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _promoRow(List<Promo> promos) {
    return Row(
      children: [
        for (var i = 0; i < promos.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: PromoCard(
              promo: promos[i],
              height: 150,
              titleSize: 14,
              onTap: () => _showAll(CollectionFilter.all),
            ),
          ),
        ],
      ],
    );
  }
}

/// Thin wrapper so the hero image uses the same loading/error handling.
class NetHeroImage extends StatelessWidget {
  const NetHeroImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const ColoredBox(color: kGrey),
      errorBuilder: (context, error, stackTrace) => const ColoredBox(
        color: kGrey,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
        ),
      ),
    );
  }
}
