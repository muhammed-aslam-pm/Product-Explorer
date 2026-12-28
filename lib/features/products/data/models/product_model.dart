import 'package:product_explorer/features/products/data/models/review_model.dart';
import 'package:product_explorer/features/products/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    super.brand,
    required super.availabilityStatus,
    required super.warrantyInformation,
    required super.shippingInformation,
    required super.returnPolicy,
    required List<ReviewModel> super.reviews,
    required super.thumbnail,
    required super.images,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      stock: (json['stock'] as num).toInt(),
      brand: json['brand'] as String?,
      availabilityStatus: json['availabilityStatus'] as String,
      warrantyInformation: json['warrantyInformation'] as String,
      shippingInformation: json['shippingInformation'] as String,
      returnPolicy: json['returnPolicy'] as String,
      reviews: (json['reviews'] as List<dynamic>? ?? const [])
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      thumbnail: json['thumbnail'] as String,
      images: (json['images'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'availabilityStatus': availabilityStatus,
      'warrantyInformation': warrantyInformation,
      'shippingInformation': shippingInformation,
      'returnPolicy': returnPolicy,
      'reviews': reviews
          .map(
            (e) => (e is ReviewModel
                    ? e
                    : ReviewModel(
                        rating: e.rating,
                        comment: e.comment,
                        date: e.date,
                        reviewerName: e.reviewerName,
                      ))
                .toJson(),
          )
          .toList(),
      'thumbnail': thumbnail,
      'images': images,
    };
  }
}
