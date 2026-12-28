import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

class ProductLocalDataSource {
  const ProductLocalDataSource(this._box);

  final Box<String> _box;

  Future<void> cacheProduct(ProductModel product) async {
    await _box.put(product.id.toString(), jsonEncode(product.toJson()));
  }

  Future<void> cacheProducts(List<ProductModel> products) async {
    final entries = <String, String>{
      for (final product in products)
        product.id.toString(): jsonEncode(product.toJson()),
    };
    await _box.putAll(entries);
  }

  List<ProductModel> getCachedProducts() {
    final products = _box.values
        .map(
          (raw) => ProductModel.fromJson(
            jsonDecode(raw) as Map<String, dynamic>,
          ),
        )
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return products;
  }

  ProductModel? getCachedProduct(int id) {
    final raw = _box.get(id.toString());
    if (raw == null) return null;
    return ProductModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
