import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:product_catalog/core/constants/api_constants.dart';
import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/features/catalog/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  const ProductRemoteDataSourceImpl({required this.client});

  final http.Client client;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    try {
      final response = await client
          .get(
            ApiConstants.productsUri,
            headers: const {'Accept': 'application/json'},
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode != 200) {
        throw ServerException(
          'Server error (${response.statusCode})',
          response.statusCode,
        );
      }

      // bodyBytes + utf8: charset header na ho tab bhi sahi decode hota hai.
      return ProductModel.listFromJsonString(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const NetworkException('Request timed out. Please try again.');
    } on http.ClientException {
      // SocketException (internet nahi / server band) yahan wrap ho kar aata hai.
      throw const NetworkException();
    }
  }
}
