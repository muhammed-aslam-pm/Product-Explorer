import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_explorer/features/products/presentation/widgets/empty_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/error_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/loading_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_card.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductListCubit>()..loadProducts(),
      child: const _ProductListView(),
    );
  }
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ProductListCubit>().loadMore();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<ProductListCubit>().submitSearch('');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Explorer'),
        actions: [
          BlocBuilder<ProductListCubit, ProductListState>(
            builder: (context, state) {
              if (state is! ProductListLoaded) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${state.products.length}/${state.total}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) {
                return TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (text) =>
                      context.read<ProductListCubit>().searchProducts(text),
                  onSubmitted: (text) =>
                      context.read<ProductListCubit>().submitSearch(text),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: value.text.isNotEmpty
                        ? IconButton(
                            onPressed: _clearSearch,
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                          )
                        : null,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: BlocConsumer<ProductListCubit, ProductListState>(
              listenWhen: (previous, current) {
                if (current is! ProductListLoaded) return false;
                final prevLoadMore = previous is ProductListLoaded
                    ? previous.loadMoreError
                    : null;
                final prevRefresh = previous is ProductListLoaded
                    ? previous.refreshError
                    : null;
                return (current.loadMoreError != null &&
                        current.loadMoreError != prevLoadMore) ||
                    (current.refreshError != null &&
                        current.refreshError != prevRefresh);
              },
              listener: (context, state) {
                if (state is! ProductListLoaded) return;
                final message = state.refreshError ?? state.loadMoreError;
                if (message != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                }
              },
              builder: (context, state) {
                return switch (state) {
                  ProductListInitial() ||
                  ProductListLoading() =>
                    const LoadingView(),
                  ProductListEmpty(:final query) => EmptyView(
                      message: query.isEmpty
                          ? 'No products found.'
                          : 'No products found for "$query".',
                      actionLabel: query.isEmpty ? 'Refresh' : 'Clear search',
                      onRefresh: query.isEmpty
                          ? () => context.read<ProductListCubit>().refresh()
                          : _clearSearch,
                    ),
                  ProductListError(:final message) => ErrorView(
                      message: message,
                      onRetry: () =>
                          context.read<ProductListCubit>().loadProducts(),
                    ),
                  ProductListLoaded(
                    :final products,
                    :final isFromCache,
                    :final isLoadingMore,
                  ) =>
                    Column(
                      children: [
                        if (isFromCache)
                          Material(
                            color: colorScheme.tertiaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.cloud_off_rounded,
                                    size: 18,
                                    color: colorScheme.onTertiaryContainer,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Offline mode — showing cached products',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onTertiaryContainer,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => context
                                        .read<ProductListCubit>()
                                        .loadProducts(),
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          colorScheme.onTertiaryContainer,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () =>
                                context.read<ProductListCubit>().refresh(),
                            child: ListView.separated(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                              itemCount:
                                  products.length + (isLoadingMore ? 1 : 0),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                if (index >= products.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                                return ProductCard(
                                  product: products[index],
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ProductDetailPage(
                                          productId: products[index].id,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
