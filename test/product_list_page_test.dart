import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/core/error/failure.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';
import 'package:product_explorer/features/products/presentation/widgets/empty_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/error_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/loading_view.dart';
import 'package:product_explorer/features/products/presentation/widgets/product_card.dart';
import 'package:product_explorer/main.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late _MockProductRepository repository;

  const testProduct = Product(
    id: 1,
    title: 'Essence Mascara Lash Princess',
    description: 'A great mascara.',
    category: 'beauty',
    price: 9.99,
    discountPercentage: 7.17,
    rating: 4.94,
    stock: 5,
    brand: 'Essence',
    availabilityStatus: 'Low Stock',
    warrantyInformation: '1 month warranty',
    shippingInformation: 'Ships in 1 month',
    returnPolicy: '30 days return policy',
    reviews: [],
    thumbnail: 'https://example.com/thumb.png',
    images: ['https://example.com/1.png'],
  );

  setUp(() {
    repository = _MockProductRepository();
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => (products: [testProduct], total: 1, isFromCache: false),
    );
    when(() => repository.getProduct(1)).thenAnswer((_) async => testProduct);

    getIt.registerFactory<ProductListCubit>(() => ProductListCubit(repository));
    getIt.registerFactory<ProductDetailCubit>(
      () => ProductDetailCubit(repository),
    );
  });

  tearDown(getIt.reset);

  testWidgets('Tapping ProductCard navigates to ProductDetailPage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProductExplorerApp());
    await tester.pump();
    await tester.pump();

    expect(find.byType(ProductCard), findsOneWidget);

    await tester.tap(find.byType(ProductCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ProductDetailPage), findsOneWidget);
    expect(find.text('Product Details'), findsOneWidget);
  });

  testWidgets(
    'Search shows loading, empty with clear search, and error with retry',
    (WidgetTester tester) async {
      final searchCompleter =
          Completer<({List<Product> products, int total, bool isFromCache})>();

      when(
        () => repository.getProducts(limit: 20, skip: 0, query: 'unknown'),
      ).thenAnswer((_) => searchCompleter.future);

      await tester.pumpWidget(const ProductExplorerApp());
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'unknown');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);

      searchCompleter.complete((
        products: <Product>[],
        total: 0,
        isFromCache: false,
      ));
      await tester.pump();
      await tester.pump();

      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('No products found for "unknown".'), findsOneWidget);

      await tester.tap(find.text('Clear search'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(ProductCard), findsOneWidget);

      var failCount = 0;
      when(
        () => repository.getProducts(limit: 20, skip: 0, query: 'phone'),
      ).thenAnswer((_) async {
        failCount++;
        if (failCount == 1) {
          throw const NetworkFailure('Search failed');
        }
        return (products: [testProduct], total: 1, isFromCache: false);
      });

      await tester.enterText(find.byType(TextField), 'phone');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      await tester.pump();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Search failed'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(ProductCard), findsOneWidget);
    },
  );

  testWidgets('Shows offline banner with Retry when serving cached products', (
    WidgetTester tester,
  ) async {
    var calls = 0;
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async {
      calls++;
      return (products: [testProduct], total: 1, isFromCache: calls == 1);
    });

    await tester.pumpWidget(const ProductExplorerApp());
    await tester.pump();
    await tester.pump();

    expect(find.text('Offline mode — showing cached products'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Offline mode — showing cached products'), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
  });
}
