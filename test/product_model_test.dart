import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/features/products/data/models/product_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('parses null brand and int price/discount/rating into doubles', () {
      final json = <String, dynamic>{
        'id': 42,
        'title': 'Generic Item',
        'description': 'Simple description',
        'category': 'groceries',
        'price': 10,
        'discountPercentage': 5,
        'rating': 4,
        'stock': 12,
        'brand': null,
        'availabilityStatus': 'In Stock',
        'warrantyInformation': 'No warranty',
        'shippingInformation': 'Ships in 2 days',
        'returnPolicy': '7 days return',
        'reviews': [
          {
            'rating': 5,
            'comment': 'Great!',
            'date': '2024-05-23T08:56:21.618Z',
            'reviewerName': 'Alice',
          },
        ],
        'thumbnail': 'https://example.com/thumb.png',
        'images': ['https://example.com/1.png'],
      };

      final product = ProductModel.fromJson(json);

      expect(product.id, 42);
      expect(product.brand, isNull);
      expect(product.price, 10.0);
      expect(product.discountPercentage, 5.0);
      expect(product.rating, 4.0);
      expect(product.reviews, hasLength(1));
      expect(product.reviews.first.reviewerName, 'Alice');

      final encoded = product.toJson();
      expect(ProductModel.fromJson(encoded), product);
    });
  });
}
