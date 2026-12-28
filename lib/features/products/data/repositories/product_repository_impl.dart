import 'package:dio/dio.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<({List<ProductModel> products, int total})> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      return await _remoteDataSource.getProducts(limit: limit, skip: skip);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const UnexpectedFailure();
    }
  }

  @override
  Future<ProductModel> getProduct(int id) async {
    try {
      return await _remoteDataSource.getProduct(id);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const UnexpectedFailure();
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
