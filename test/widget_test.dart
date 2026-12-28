import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/core/di/injection.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';
import 'package:product_explorer/features/products/domain/repositories/product_repository.dart';
import 'package:product_explorer/features/products/presentation/cubit/product_list_cubit.dart';
import 'package:product_explorer/main.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late _MockProductRepository repository;

  setUp(() {
    repository = _MockProductRepository();
    when(() => repository.getProducts(limit: any(named: 'limit'), skip: any(named: 'skip')))
        .thenAnswer((_) async => (products: <Product>[], total: 0));

    getIt.registerFactory<ProductListCubit>(() => ProductListCubit(repository));
  });

  tearDown(getIt.reset);

  testWidgets('ProductExplorerApp renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductExplorerApp());
    await tester.pump();

    expect(find.text('Product Explorer'), findsOneWidget);
  });
}
