import 'dart:convert';

import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.title,
    required super.description,
    required super.price,
    required super.category,
    required super.imageUrl,
  });

  /// Required fields: id, title, price. Baaqi optional hain (default values).
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    try {
      return ProductModel(
        id: json['id'] as int,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        price: (json['price'] as num).toDouble(),
        category: (json['category'] as String?) ?? 'Uncategorized',
        imageUrl: (json['imageUrl'] as String?) ?? '',
      );
    } on TypeError {
      throw ParsingException('Invalid product JSON: $json');
    }
  }

  /// JSON string (array) -> List<ProductModel>.
  static List<ProductModel> listFromJsonString(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      throw const ParsingException('Response is not valid JSON');
    }

    if (decoded is! List) {
      throw const ParsingException('Expected a JSON array of products');
    }

    return decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const ParsingException('Product item is not a JSON object');
          }
          return ProductModel.fromJson(item);
        })
        .toList();
  }

  /// Offline caching (agla step) ke liye pehle se tayar.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
      };
}
