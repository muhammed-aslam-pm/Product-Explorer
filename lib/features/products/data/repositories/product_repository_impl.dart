import 'package:dio/dio.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
  );

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  @override
  Future<({List<ProductModel> products, int total, bool isFromCache})>
      getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
    try {
      final result = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
        query: query,
      );
      await _safeCacheProducts(result.products);
      return (
        products: result.products,
        total: result.total,
        isFromCache: false,
      );
    } on DioException catch (e) {
      final failure = _mapDioException(e);
      if (failure is NetworkFailure && skip == 0) {
        final cached = _safeGetCachedProducts();
        if (cached.isNotEmpty) {
          final filtered = _filterCachedProducts(cached, query);
          return (
            products: filtered,
            total: filtered.length,
            isFromCache: true,
          );
        }
      }
      throw failure;
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  List<ProductModel> _filterCachedProducts(
    List<ProductModel> cached,
    String? query,
  ) {
    final trimmed = query?.trim().toLowerCase();
    if (trimmed == null || trimmed.isEmpty) return cached;
    return cached.where((product) {
      return product.title.toLowerCase().contains(trimmed) ||
          product.category.toLowerCase().contains(trimmed) ||
          (product.brand?.toLowerCase().contains(trimmed) ?? false);
    }).toList();
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    try {
      final product = await _remoteDataSource.getProduct(id);
      await _safeCacheProduct(product);
      return product;
    } on DioException catch (e) {
      final failure = _mapDioException(e);
      if (failure is NetworkFailure) {
        final cached = _safeGetCachedProduct(id);
        if (cached != null) return cached;
      }
      throw failure;
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  Future<void> _safeCacheProducts(List<ProductModel> products) async {
    try {
      await _localDataSource.cacheProducts(products);
    } catch (_) {
      // Cache write errors must not fail an online request.
    }
  }

  Future<void> _safeCacheProduct(ProductModel product) async {
    try {
      await _localDataSource.cacheProduct(product);
    } catch (_) {
      // Cache write errors must not fail an online request.
    }
  }

  List<ProductModel> _safeGetCachedProducts() {
    try {
      return _localDataSource.getCachedProducts();
    } catch (_) {
      return const [];
    }
  }

  ProductModel? _safeGetCachedProduct(int id) {
    try {
      return _localDataSource.getCachedProduct(id);
    } catch (_) {
      return null;
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure('Request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        return ServerFailure(
          'Server error (${statusCode ?? 'unknown'}).',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const UnexpectedFailure('Request was cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnexpectedFailure();
    }
  }
}
