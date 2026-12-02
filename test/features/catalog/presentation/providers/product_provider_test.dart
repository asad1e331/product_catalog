import 'package:flutter_test/flutter_test.dart';

import 'package:product_catalog/core/error/failures.dart';
import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';
import 'package:product_catalog/features/catalog/domain/repositories/product_repository.dart';
import 'package:product_catalog/features/catalog/domain/usecases/get_products.dart';
import 'package:product_catalog/features/catalog/presentation/providers/product_provider.dart';

class _FakeRepository implements ProductRepository {
  _FakeRepository(this._handler);

  final Future<Result<List<Product>>> Function() _handler;

  @override
  Future<Result<List<Product>>> getProducts() => _handler();
}

void main() {
  const product = Product(
    id: 1,
    title: 'A',
    description: 'a',
    price: 1,
    category: 'x',
    imageUrl: '',
  );

  ProductProvider buildProvider(Future<Result<List<Product>>> Function() handler) {
    return ProductProvider(getProducts: GetProducts(_FakeRepository(handler)));
  }

  test('starts in the initial state', () {
    final provider = buildProvider(() async => const Success([product]));

    expect(provider.status, ProductStatus.initial);
    expect(provider.products, isEmpty);
    expect(provider.errorMessage, isNull);
  });

  test('goes loading -> success and exposes the products', () async {
    final provider = buildProvider(() async => const Success([product]));
    final statuses = <ProductStatus>[];
    provider.addListener(() => statuses.add(provider.status));

    await provider.fetchProducts();

    expect(statuses, [ProductStatus.loading, ProductStatus.success]);
    expect(provider.products, hasLength(1));
    expect(provider.errorMessage, isNull);
  });

  test('goes loading -> error and exposes the message', () async {
    final provider = buildProvider(
      () async => const FailureResult(NetworkFailure('No internet connection')),
    );
    final statuses = <ProductStatus>[];
    provider.addListener(() => statuses.add(provider.status));

    await provider.fetchProducts();

    expect(statuses, [ProductStatus.loading, ProductStatus.error]);
    expect(provider.errorMessage, 'No internet connection');
  });

  test('can recover from an error by fetching again', () async {
    var shouldFail = true;
    final provider = buildProvider(() async {
      return shouldFail
          ? const FailureResult(ServerFailure('Server error (500)'))
          : const Success([product]);
    });

    await provider.fetchProducts();
    expect(provider.status, ProductStatus.error);

    shouldFail = false;
    await provider.fetchProducts();

    expect(provider.status, ProductStatus.success);
    expect(provider.errorMessage, isNull);
    expect(provider.products, hasLength(1));
  });
}
