import 'package:flutter_test/flutter_test.dart';

import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/core/error/failures.dart';
import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/data/datasources/product_remote_data_source.dart';
import 'package:product_catalog/features/catalog/data/models/product_model.dart';
import 'package:product_catalog/features/catalog/data/repositories/product_repository_impl.dart';

class _FakeDataSource implements ProductRemoteDataSource {
  _FakeDataSource(this._handler);

  final Future<List<ProductModel>> Function() _handler;

  @override
  Future<List<ProductModel>> fetchProducts() => _handler();
}

void main() {
  const model = ProductModel(
    id: 1,
    title: 'A',
    description: 'a',
    price: 1,
    category: 'x',
    imageUrl: '',
  );

  ProductRepositoryImpl buildRepository(Future<List<ProductModel>> Function() handler) {
    return ProductRepositoryImpl(remoteDataSource: _FakeDataSource(handler));
  }

  test('returns Success with products', () async {
    final result = await buildRepository(() async => [model]).getProducts();

    expect(result, isA<Success>());
    expect((result as Success).data, hasLength(1));
  });

  test('maps NetworkException to NetworkFailure', () async {
    final result = await buildRepository(
      () async => throw const NetworkException('offline'),
    ).getProducts();

    expect(result, isA<FailureResult>());
    final failure = (result as FailureResult).failure;
    expect(failure, isA<NetworkFailure>());
    expect(failure.message, 'offline');
  });

  test('maps ServerException to ServerFailure', () async {
    final result = await buildRepository(
      () async => throw const ServerException('boom', 500),
    ).getProducts();

    expect((result as FailureResult).failure, isA<ServerFailure>());
  });

  test('maps ParsingException to ParsingFailure', () async {
    final result = await buildRepository(
      () async => throw const ParsingException(),
    ).getProducts();

    expect((result as FailureResult).failure, isA<ParsingFailure>());
  });

  test('maps unknown errors to UnexpectedFailure', () async {
    final result = await buildRepository(
      () async => throw StateError('unknown'),
    ).getProducts();

    expect((result as FailureResult).failure, isA<UnexpectedFailure>());
  });
}
