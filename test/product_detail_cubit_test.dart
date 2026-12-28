import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_state.dart';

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

  group('ProductDetailCubit', () {
    blocTest<ProductDetailCubit, ProductDetailState>(
      'emits [loading, loaded] when loadProduct succeeds',
      build: () {
        when(() => repository.getProduct(1)).thenAnswer((_) async => product1);
        return ProductDetailCubit(repository);
      },
      act: (cubit) => cubit.loadProduct(1),
      expect: () => const [
        ProductDetailLoading(),
        ProductDetailLoaded(product1),
      ],
    );

    blocTest<ProductDetailCubit, ProductDetailState>(
      'emits [loading, error] and retries successfully',
      build: () {
        var calls = 0;
        when(() => repository.getProduct(1)).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw const NetworkFailure('No connection');
          }
          return product1;
        });
        return ProductDetailCubit(repository);
      },
      act: (cubit) async {
        await cubit.loadProduct(1);
        await cubit.retry();
      },
      expect: () => const [
        ProductDetailLoading(),
        ProductDetailError('No connection'),
        ProductDetailLoading(),
        ProductDetailLoaded(product1),
      ],
    );

    test('does not emit or throw when closed during loadProduct', () async {
      final completer = Completer<Product>();
      when(() => repository.getProduct(1)).thenAnswer((_) => completer.future);

      final cubit = ProductDetailCubit(repository);
      final future = cubit.loadProduct(1);
      await cubit.close();
      completer.complete(product1);

      await expectLater(future, completes);
    });
  });
}
