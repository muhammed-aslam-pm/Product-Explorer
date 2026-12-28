import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit(this._repository) : super(const ProductListInitial());

  static const int _pageSize = 20;

  final ProductRepository _repository;
  bool _isFetching = false;

  Future<void> loadProducts() => _fetchInitial();

  Future<void> refresh() async {
    final current = state;
    if (current is! ProductListLoaded) {
      await _fetchInitial();
      return;
    }
    if (_isFetching) return;

    _isFetching = true;
    emit(current.copyWith(clearRefreshError: true, clearLoadMoreError: true));

    try {
      final result = await _repository.getProducts(limit: _pageSize, skip: 0);
      if (isClosed) return;
      if (result.products.isEmpty) {
        emit(const ProductListEmpty());
      } else {
        emit(ProductListLoaded(
          products: result.products,
          total: result.total,
          isFromCache: result.isFromCache,
        ));
      }
    } on Failure catch (e) {
      if (isClosed) return;
      emit(current.copyWith(refreshError: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(refreshError: 'An unexpected error occurred.'));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _fetchInitial() async {
    if (_isFetching) return;
    _isFetching = true;
    emit(const ProductListLoading());

    try {
      final result = await _repository.getProducts(limit: _pageSize, skip: 0);
      if (isClosed) return;
      if (result.products.isEmpty) {
        emit(const ProductListEmpty());
      } else {
        emit(ProductListLoaded(
          products: result.products,
          total: result.total,
          isFromCache: result.isFromCache,
        ));
      }
    } on Failure catch (e) {
      if (isClosed) return;
      emit(ProductListError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(const ProductListError('An unexpected error occurred.'));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductListLoaded) return;
    if (_isFetching || current.isLoadingMore || !current.hasMore) return;

    _isFetching = true;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    try {
      final result = await _repository.getProducts(
        limit: _pageSize,
        skip: current.products.length,
      );
      if (isClosed) return;
      emit(ProductListLoaded(
        products: [...current.products, ...result.products],
        total: result.total,
        isFromCache: result.isFromCache,
      ));
    } on Failure catch (e) {
      if (isClosed) return;
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: e.message,
      ));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Failed to load more products.',
      ));
    } finally {
      _isFetching = false;
    }
  }
}
