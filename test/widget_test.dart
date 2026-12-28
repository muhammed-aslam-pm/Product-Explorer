import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_detail_cubit.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/features/products/presentation/pages/product_detail_page.dart';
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
    when(() => repository.getProducts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
        )).thenAnswer(
      (_) async => (products: [testProduct], total: 1, isFromCache: false),
    );
    when(() => repository.getProduct(1)).thenAnswer((_) async => testProduct);

    getIt.registerFactory<ProductListCubit>(() => ProductListCubit(repository));
    getIt.registerFactory<ProductDetailCubit>(
      () => ProductDetailCubit(repository),
    );
  });

  tearDown(getIt.reset);

  testWidgets('Tapping ProductCard navigates to ProductDetailPage',
      (WidgetTester tester) async {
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
}
