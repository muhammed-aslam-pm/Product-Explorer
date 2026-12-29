import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/data/datasources/product_local_data_source.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';
import 'package:product_explorer/features/products/data/repositories/product_repository_impl.dart';

class _MockRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class _MockLocalDataSource extends Mock implements ProductLocalDataSource {}

void main() {
  late _MockRemoteDataSource remote;
  late _MockLocalDataSource local;
  late ProductRepositoryImpl repository;

  const sampleProduct = ProductModel(
    id: 1,
    title: 'Sample',
    description: 'Desc',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 5.0,
    rating: 4.5,
    stock: 10,
    brand: 'Brand',
    availabilityStatus: 'In Stock',
    warrantyInformation: '1 year',
    shippingInformation: 'Ships tomorrow',
    returnPolicy: '30 days',
    reviews: [],
    thumbnail: 'https://example.com/t.png',
    images: ['https://example.com/1.png'],
  );

  DioException dioError(DioExceptionType type, {int? statusCode}) {
    final requestOptions = RequestOptions(path: '/products');
    return DioException(
      requestOptions: requestOptions,
      type: type,
      response: statusCode != null
          ? Response(requestOptions: requestOptions, statusCode: statusCode)
          : null,
    );
  }

  setUp(() {
    remote = _MockRemoteDataSource();
    local = _MockLocalDataSource();
    repository = ProductRepositoryImpl(remote, local);
  });

  group('ProductRepositoryImpl.getProducts', () {
    test('saves to cache on online fetch and ignores cache write error',
        () async {
      when(() => remote.getProducts(limit: 20, skip: 0))
          .thenAnswer((_) async => (products: [sampleProduct], total: 50));
      when(() => local.cacheProducts([sampleProduct]))
          .thenThrow(Exception('disk full'));

      final result = await repository.getProducts(limit: 20, skip: 0);

      expect(result.products, [sampleProduct]);
      expect(result.total, 50);
      expect(result.isFromCache, isFalse);
      verify(() => local.cacheProducts([sampleProduct])).called(1);
    });

    test('filters cached products on NetworkFailure when query is provided',
        () async {
      const otherProduct = ProductModel(
        id: 2,
        title: 'Laptop',
        description: 'Desc',
        category: 'laptops',
        price: 999.0,
        discountPercentage: 0,
        rating: 4.8,
        stock: 3,
        brand: 'Tech',
        availabilityStatus: 'In Stock',
        warrantyInformation: '1 year',
        shippingInformation: 'Ships tomorrow',
        returnPolicy: '30 days',
        reviews: [],
        thumbnail: 'https://example.com/t2.png',
        images: ['https://example.com/2.png'],
      );
      when(() => remote.getProducts(limit: 20, skip: 0, query: 'laptop'))
          .thenThrow(dioError(DioExceptionType.connectionError));
      when(() => local.getCachedProducts())
          .thenReturn([sampleProduct, otherProduct]);

      final result =
          await repository.getProducts(limit: 20, skip: 0, query: 'laptop');

      expect(result.products, [otherProduct]);
      expect(result.total, 1);
      expect(result.isFromCache, isTrue);
    });

    test('returns cached products on NetworkFailure for first page (skip: 0)',
        () async {
      when(() => remote.getProducts(limit: 20, skip: 0))
          .thenThrow(dioError(DioExceptionType.connectionError));
      when(() => local.getCachedProducts()).thenReturn([sampleProduct]);

      final result = await repository.getProducts(limit: 20, skip: 0);

      expect(result.products, [sampleProduct]);
      expect(result.total, 1);
      expect(result.isFromCache, isTrue);
    });

    test('throws NetworkFailure on first page when cache is empty', () async {
      when(() => remote.getProducts(limit: 20, skip: 0))
          .thenThrow(dioError(DioExceptionType.connectionTimeout));
      when(() => local.getCachedProducts()).thenReturn([]);

      expect(
        () => repository.getProducts(limit: 20, skip: 0),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('throws NetworkFailure on later pages (skip > 0) even with cache',
        () async {
      when(() => remote.getProducts(limit: 20, skip: 20))
          .thenThrow(dioError(DioExceptionType.connectionError));

      expect(
        () => repository.getProducts(limit: 20, skip: 20),
        throwsA(isA<NetworkFailure>()),
      );
      verifyNever(() => local.getCachedProducts());
    });

    test('maps badResponse to ServerFailure without falling back to cache',
        () async {
      when(() => remote.getProducts(limit: 20, skip: 0))
          .thenThrow(dioError(DioExceptionType.badResponse, statusCode: 500));

      expect(
        () => repository.getProducts(limit: 20, skip: 0),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 500),
        ),
      );
      verifyNever(() => local.getCachedProducts());
    });

    test('maps cancel to UnexpectedFailure', () async {
      when(() => remote.getProducts(limit: 20, skip: 0))
          .thenThrow(dioError(DioExceptionType.cancel));

      expect(
        () => repository.getProducts(limit: 20, skip: 0),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });

  group('ProductRepositoryImpl.getProduct', () {
    test('returns cached product on NetworkFailure', () async {
      when(() => remote.getProduct(1))
          .thenThrow(dioError(DioExceptionType.connectionError));
      when(() => local.getCachedProduct(1)).thenReturn(sampleProduct);

      final result = await repository.getProduct(1);

      expect(result, sampleProduct);
    });

    test('throws NetworkFailure when product is not cached', () async {
      when(() => remote.getProduct(1))
          .thenThrow(dioError(DioExceptionType.connectionError));
      when(() => local.getCachedProduct(1)).thenReturn(null);

      expect(
        () => repository.getProduct(1),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('maps badResponse to ServerFailure', () async {
      when(() => remote.getProduct(1))
          .thenThrow(dioError(DioExceptionType.badResponse, statusCode: 404));

      expect(
        () => repository.getProduct(1),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 404),
        ),
      );
    });
  });
}
