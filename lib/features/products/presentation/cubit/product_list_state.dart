import 'package:equatable/equatable.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

sealed class ProductListState extends Equatable {
  const ProductListState();

  @override
  List<Object?> get props => [];
}

class ProductListInitial extends ProductListState {
  const ProductListInitial();
}

class ProductListLoading extends ProductListState {
  const ProductListLoading();
}

class ProductListLoaded extends ProductListState {
  const ProductListLoaded({
    required this.products,
    required this.total,
    this.query = '',
    this.isFromCache = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.refreshError,
  });

  final List<Product> products;
  final int total;
  final String query;
  final bool isFromCache;
  final bool isLoadingMore;
  final String? loadMoreError;
  final String? refreshError;

  bool get hasMore => products.length < total;

  ProductListLoaded copyWith({
    List<Product>? products,
    int? total,
    String? query,
    bool? isFromCache,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    String? refreshError,
    bool clearRefreshError = false,
  }) {
    return ProductListLoaded(
      products: products ?? this.products,
      total: total ?? this.total,
      query: query ?? this.query,
      isFromCache: isFromCache ?? this.isFromCache,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
      refreshError:
          clearRefreshError ? null : (refreshError ?? this.refreshError),
    );
  }

  @override
  List<Object?> get props => [
        products,
        total,
        query,
        isFromCache,
        isLoadingMore,
        loadMoreError,
        refreshError,
      ];
}

class ProductListEmpty extends ProductListState {
  const ProductListEmpty({this.query = ''});

  final String query;

  @override
  List<Object?> get props => [query];
}

class ProductListError extends ProductListState {
  const ProductListError(this.message, {this.query = ''});

  final String message;
  final String query;

  @override
  List<Object?> get props => [message, query];
}
