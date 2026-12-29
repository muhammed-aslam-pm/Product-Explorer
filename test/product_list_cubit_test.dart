import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_state.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late _MockProductRepository repository;

  const product1 = Product(
    id: 1,
    title: 'Product 1',
    description: 'Desc',
    category: 'beauty',
    price: 10.0,
    discountPercentage: 0,
    rating: 4.5,
    stock: 5,
    availabilityStatus: 'In Stock',
    warrantyInformation: '1 year',
    shippingInformation: 'Ships soon',
    returnPolicy: '30 days',
    reviews: [],
    thumbnail: 'https://example.com/1.png',
    images: [],
  );

  setUp(() {
    repository = _MockProductRepository();
  });

  group('ProductListCubit', () {
    blocTest<ProductListCubit, ProductListState>(
      'emits [loading, loaded] when loadProducts succeeds',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async => (products: [product1], total: 1, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => [
        const ProductListLoading(),
        const ProductListLoaded(products: [product1], total: 1),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'emits [loading, empty] when loadProducts returns empty list',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async => (products: <Product>[], total: 0, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => const [
        ProductListLoading(),
        ProductListEmpty(),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'emits [loading, error] when loadProducts fails',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0))
            .thenThrow(const NetworkFailure('No internet'));
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.loadProducts(),
      expect: () => const [
        ProductListLoading(),
        ProductListError('No internet'),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'keeps list and sets loadMoreError when loadMore fails',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async => (products: [product1], total: 25, isFromCache: false),
        );
        when(() => repository.getProducts(limit: 20, skip: 1))
            .thenThrow(const NetworkFailure('Timeout'));
        return ProductListCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadProducts();
        await cubit.loadMore();
      },
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 25),
        ProductListLoaded(products: [product1], total: 25, isLoadingMore: true),
        ProductListLoaded(
          products: [product1],
          total: 25,
          isLoadingMore: false,
          loadMoreError: 'Timeout',
        ),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'keeps list and sets refreshError when refresh fails',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0)).thenAnswer(
          (_) async => (products: [product1], total: 1, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadProducts();
        when(() => repository.getProducts(limit: 20, skip: 0))
            .thenThrow(const ServerFailure('Server down', statusCode: 503));
        await cubit.refresh();
      },
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 1),
        ProductListLoaded(
          products: [product1],
          total: 1,
          refreshError: 'Server down',
        ),
      ],
    );

    test('does not emit or throw when closed during loadProducts', () async {
      final completer =
          Completer<({List<Product> products, int total, bool isFromCache})>();
      when(() => repository.getProducts(limit: 20, skip: 0))
          .thenAnswer((_) => completer.future);

      final cubit = ProductListCubit(repository);
      final future = cubit.loadProducts();
      await cubit.close();
      completer.complete((products: [product1], total: 1, isFromCache: false));

      await expectLater(future, completes);
    });

    blocTest<ProductListCubit, ProductListState>(
      'submitSearch emits [loading, loaded] with query',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0, query: 'phone'))
            .thenAnswer(
          (_) async => (products: [product1], total: 1, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.submitSearch(' phone '),
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 1, query: 'phone'),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'submitSearch emits [loading, empty(query)] when no results match',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0, query: 'xyz'))
            .thenAnswer(
          (_) async => (products: <Product>[], total: 0, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.submitSearch('xyz'),
      expect: () => const [
        ProductListLoading(),
        ProductListEmpty(query: 'xyz'),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'submitSearch error can be retried with loadProducts keeping query',
      build: () {
        var calls = 0;
        when(() => repository.getProducts(limit: 20, skip: 0, query: 'phone'))
            .thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const NetworkFailure('Offline');
          }
          return (products: [product1], total: 1, isFromCache: false);
        });
        return ProductListCubit(repository);
      },
      act: (cubit) async {
        await cubit.submitSearch('phone');
        await cubit.loadProducts();
      },
      expect: () => const [
        ProductListLoading(),
        ProductListError('Offline', query: 'phone'),
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 1, query: 'phone'),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'searchProducts debounces and triggers search after 400ms',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0, query: 'watch'))
            .thenAnswer(
          (_) async => (products: [product1], total: 1, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) => cubit.searchProducts('watch'),
      wait: const Duration(milliseconds: 450),
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 1, query: 'watch'),
      ],
    );

    blocTest<ProductListCubit, ProductListState>(
      'loadMore passes active search query to repository',
      build: () {
        when(() => repository.getProducts(limit: 20, skip: 0, query: 'phone'))
            .thenAnswer(
          (_) async => (products: [product1], total: 2, isFromCache: false),
        );
        when(() => repository.getProducts(limit: 20, skip: 1, query: 'phone'))
            .thenAnswer(
          (_) async => (products: [product1], total: 2, isFromCache: false),
        );
        return ProductListCubit(repository);
      },
      act: (cubit) async {
        await cubit.submitSearch('phone');
        await cubit.loadMore();
      },
      expect: () => const [
        ProductListLoading(),
        ProductListLoaded(products: [product1], total: 2, query: 'phone'),
        ProductListLoaded(
          products: [product1],
          total: 2,
          query: 'phone',
          isLoadingMore: true,
        ),
        ProductListLoaded(
          products: [product1, product1],
          total: 2,
          query: 'phone',
        ),
      ],
    );
  });
}
