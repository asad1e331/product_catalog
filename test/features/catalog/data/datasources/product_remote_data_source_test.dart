import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/features/catalog/data/datasources/product_remote_data_source.dart';

void main() {
  final body = jsonEncode([
    {'id': 1, 'title': 'A', 'description': 'a', 'price': 1.5, 'category': 'x', 'imageUrl': ''},
    {'id': 2, 'title': 'B', 'description': 'b', 'price': 2, 'category': 'y', 'imageUrl': ''},
  ]);

  ProductRemoteDataSourceImpl buildDataSource(
    Future<http.Response> Function(http.Request) handler,
  ) {
    return ProductRemoteDataSourceImpl(client: MockClient(handler));
  }

  test('returns parsed models and calls the /products endpoint', () async {
    late Uri requestedUri;
    final dataSource = buildDataSource((request) async {
      requestedUri = request.url;
      return http.Response(body, 200);
    });

    final models = await dataSource.fetchProducts();

    expect(requestedUri.path, '/products');
    expect(models, hasLength(2));
    expect(models.first.title, 'A');
    expect(models.last.price, 2.0);
  });

  test('throws ServerException on a non-200 status code', () async {
    final dataSource = buildDataSource((_) async => http.Response('oops', 500));

    expect(
      dataSource.fetchProducts(),
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', 500)),
    );
  });

  test('throws ParsingException when the body is not valid JSON', () async {
    final dataSource = buildDataSource((_) async => http.Response('<html>', 200));

    expect(dataSource.fetchProducts(), throwsA(isA<ParsingException>()));
  });

  test('throws NetworkException when the connection fails', () async {
    final dataSource = buildDataSource(
      (_) async => throw http.ClientException('connection refused'),
    );

    expect(dataSource.fetchProducts(), throwsA(isA<NetworkException>()));
  });

  test('throws NetworkException on timeout', () async {
    final dataSource = buildDataSource(
      (_) async => throw TimeoutException('too slow'),
    );

    expect(dataSource.fetchProducts(), throwsA(isA<NetworkException>()));
  });
}
