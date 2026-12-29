import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:product_explorer/features/products/data/datasources/product_remote_data_source.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;
  late ProductRemoteDataSource dataSource;

  final sampleJson = <String, dynamic>{
    'id': 1,
    'title': 'Phone',
    'description': 'Smart phone',
    'category': 'smartphones',
    'price': 499,
    'discountPercentage': 10,
    'rating': 4.5,
    'stock': 8,
    'brand': 'Brand',
    'availabilityStatus': 'In Stock',
    'warrantyInformation': '1 year',
    'shippingInformation': 'Ships soon',
    'returnPolicy': '30 days',
    'reviews': <dynamic>[],
    'thumbnail': 'https://example.com/t.png',
    'images': ['https://example.com/1.png'],
  };

  setUp(() {
    dio = _MockDio();
    dataSource = ProductRemoteDataSource(dio: dio);
  });

  test('calls /products when query is null or blank', () async {
    when(
      () => dio.get<Map<String, dynamic>>(
        '/products',
        queryParameters: {'limit': 20, 'skip': 0},
      ),
    ).thenAnswer(
      (_) async => Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: '/products'),
        data: {
          'products': [sampleJson],
          'total': 1,
        },
      ),
    );

    final result = await dataSource.getProducts(limit: 20, skip: 0, query: '  ');

    expect(result.products, hasLength(1));
    expect(result.total, 1);
    verify(
      () => dio.get<Map<String, dynamic>>(
        '/products',
        queryParameters: {'limit': 20, 'skip': 0},
      ),
    ).called(1);
  });

  test('calls /products/search with trimmed q when query is non-empty',
      () async {
    when(
      () => dio.get<Map<String, dynamic>>(
        '/products/search',
        queryParameters: {'limit': 20, 'skip': 0, 'q': 'phone'},
      ),
    ).thenAnswer(
      (_) async => Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: '/products/search'),
        data: {
          'products': [sampleJson],
          'total': 1,
        },
      ),
    );

    final result =
        await dataSource.getProducts(limit: 20, skip: 0, query: ' phone ');

    expect(result.products, hasLength(1));
    expect(result.total, 1);
    verify(
      () => dio.get<Map<String, dynamic>>(
        '/products/search',
        queryParameters: {'limit': 20, 'skip': 0, 'q': 'phone'},
      ),
    ).called(1);
  });
}
