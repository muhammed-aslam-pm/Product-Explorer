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
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> products;
  final int total;
  final bool isLoadingMore;
  final String? loadMoreError;

  bool get hasMore => products.length < total;

  ProductListLoaded copyWith({
    List<Product>? products,
    int? total,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ProductListLoaded(
      products: products ?? this.products,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError:
          clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [products, total, isLoadingMore, loadMoreError];
}

class ProductListEmpty extends ProductListState {
  const ProductListEmpty();
}

class ProductListError extends ProductListState {
  const ProductListError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
