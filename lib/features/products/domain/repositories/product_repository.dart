import 'package:product_explorer/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<({List<Product> products, int total, bool isFromCache})> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
  });

  Future<Product> getProduct(int id);
}
