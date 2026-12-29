import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';

class ProductListCubit extends Cubit<ProductListState> {
  ProductListCubit(this._repository) : super(const ProductListInitial());

  static const int _pageSize = 20;
  static const Duration _searchDebounce = Duration(milliseconds: 400);

  final ProductRepository _repository;
  bool _isFetching = false;
  int _requestToken = 0;
  String _currentQuery = '';
  Timer? _debounceTimer;

  String get currentQuery => _currentQuery;

  Future<void> loadProducts() => _fetchInitial();

  void searchProducts(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed == _currentQuery && state is! ProductListError) return;

    _debounceTimer = Timer(_searchDebounce, () {
      _currentQuery = trimmed;
      _fetchInitial(force: true);
    });
  }

  Future<void> submitSearch(String query) async {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed == _currentQuery && state is! ProductListError) return;

    _currentQuery = trimmed;
    await _fetchInitial(force: true);
  }

  Future<void> refresh() async {
    final current = state;
    if (current is! ProductListLoaded) {
      await _fetchInitial();
      return;
    }
    if (_isFetching) return;

    _isFetching = true;
    final token = ++_requestToken;
    final querySnapshot = _currentQuery;
    emit(current.copyWith(clearRefreshError: true, clearLoadMoreError: true));

    try {
      final result = await _repository.getProducts(
        limit: _pageSize,
        skip: 0,
        query: querySnapshot.isEmpty ? null : querySnapshot,
      );
      if (isClosed || token != _requestToken) return;
      if (result.products.isEmpty) {
        emit(ProductListEmpty(query: querySnapshot));
      } else {
        emit(ProductListLoaded(
          products: result.products,
          total: result.total,
          query: querySnapshot,
          isFromCache: result.isFromCache,
        ));
      }
    } on Failure catch (e) {
      if (isClosed || token != _requestToken) return;
      emit(current.copyWith(refreshError: e.message));
    } catch (_) {
      if (isClosed || token != _requestToken) return;
      emit(current.copyWith(refreshError: 'An unexpected error occurred.'));
    } finally {
      if (token == _requestToken) {
        _isFetching = false;
      }
    }
  }

  Future<void> _fetchInitial({bool force = false}) async {
    if (_isFetching && !force) return;
    _isFetching = true;
    final token = ++_requestToken;
    final querySnapshot = _currentQuery;
    emit(const ProductListLoading());

    try {
      final result = await _repository.getProducts(
        limit: _pageSize,
        skip: 0,
        query: querySnapshot.isEmpty ? null : querySnapshot,
      );
      if (isClosed || token != _requestToken) return;
      if (result.products.isEmpty) {
        emit(ProductListEmpty(query: querySnapshot));
      } else {
        emit(ProductListLoaded(
          products: result.products,
          total: result.total,
          query: querySnapshot,
          isFromCache: result.isFromCache,
        ));
      }
    } on Failure catch (e) {
      if (isClosed || token != _requestToken) return;
      emit(ProductListError(e.message, query: querySnapshot));
    } catch (_) {
      if (isClosed || token != _requestToken) return;
      emit(ProductListError('An unexpected error occurred.', query: querySnapshot));
    } finally {
      if (token == _requestToken) {
        _isFetching = false;
      }
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductListLoaded) return;
    if (_isFetching || current.isLoadingMore || !current.hasMore) return;

    _isFetching = true;
    final token = ++_requestToken;
    final querySnapshot = _currentQuery;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    try {
      final result = await _repository.getProducts(
        limit: _pageSize,
        skip: current.products.length,
        query: querySnapshot.isEmpty ? null : querySnapshot,
      );
      if (isClosed || token != _requestToken) return;
      emit(ProductListLoaded(
        products: [...current.products, ...result.products],
        total: result.total,
        query: querySnapshot,
        isFromCache: result.isFromCache,
      ));
    } on Failure catch (e) {
      if (isClosed || token != _requestToken) return;
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: e.message,
      ));
    } catch (_) {
      if (isClosed || token != _requestToken) return;
      emit(current.copyWith(
        isLoadingMore: false,
        loadMoreError: 'Failed to load more products.',
      ));
    } finally {
      if (token == _requestToken) {
        _isFetching = false;
      }
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
