import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme.dart';
import '../../logic/store/store_cubit.dart';
import '../../logic/store/store_state.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

/// Product list with search, filter and sort. Handles all four states.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreCubit, StoreState>(
      builder: (context, state) {
        final cubit = context.read<StoreCubit>();
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Shop',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              PopupMenuButton<SortOption>(
                tooltip: 'Sort',
                icon: const Icon(Icons.sort),
                initialValue: state.sort,
                onSelected: cubit.setSort,
                itemBuilder: (context) => [
                  for (final option in SortOption.values)
                    PopupMenuItem<SortOption>(
                      value: option,
                      child: Text(option.label),
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              _searchField(state, cubit),
              _filterChips(state, cubit),
              if (state.data != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${state.visible.length} products',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        state.sort.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(child: _content(state, cubit)),
            ],
          ),
        );
      },
    );
  }

  Widget _searchField(StoreState state, StoreCubit cubit) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: TextField(
        controller: _controller,
        onChanged: cubit.search,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search products',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: state.query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _controller.clear();
                    cubit.search('');
                  },
                ),
          filled: true,
          fillColor: kGrey,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _filterChips(StoreState state, StoreCubit cubit) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final filter in CollectionFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filter.label),
                selected: state.filter == filter,
                onSelected: (_) => cubit.setFilter(filter),
              ),
            ),
        ],
      ),
    );
  }

  Widget _content(StoreState state, StoreCubit cubit) {
    switch (state.status) {
      case StoreStatus.loading:
        return const LoadingView(message: 'Loading products...');
      case StoreStatus.error:
        return ErrorView(
          message: state.error ?? 'Something went wrong.',
          onRetry: cubit.load,
        );
      case StoreStatus.empty:
        return EmptyView(
          title: 'No products found',
          subtitle: 'Try a different search or filter.',
          actionLabel: 'Reset filters',
          onAction: () {
            _controller.clear();
            cubit.resetFilters();
          },
        );
      case StoreStatus.success:
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 14,
            childAspectRatio: 0.62,
          ),
          itemCount: state.visible.length,
          itemBuilder: (context, i) => ProductCard(product: state.visible[i]),
        );
    }
  }
}
