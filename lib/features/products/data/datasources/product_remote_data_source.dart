import 'package:dio/dio.dart';
import 'package:product_explorer/core/network/dio_client.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

class ProductRemoteDataSource {
  ProductRemoteDataSource({Dio? dio}) : _dio = dio ?? DioClient.create();

  final Dio _dio;

  Future<({List<ProductModel> products, int total})> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  }) async {
    final trimmedQuery = query?.trim();
    final hasQuery = trimmedQuery != null && trimmedQuery.isNotEmpty;

    final response = await _dio.get<Map<String, dynamic>>(
      hasQuery ? '/products/search' : '/products',
      queryParameters: {
        'limit': limit,
        'skip': skip,
        if (hasQuery) 'q': trimmedQuery,
      },
    );

    final data = response.data!;
    final products = (data['products'] as List<dynamic>)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final total = (data['total'] as num).toInt();

    return (products: products, total: total);
  }

  Future<ProductModel> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/products/$id');
    return ProductModel.fromJson(response.data!);
  }
}
