import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:product_catalog/app.dart';
import 'package:product_catalog/core/error/failures.dart';
import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';
import 'package:product_catalog/features/catalog/domain/repositories/product_repository.dart';
import 'package:product_catalog/features/catalog/presentation/widgets/product_tile.dart';

class _FakeRepository implements ProductRepository {
  _FakeRepository(this._handler);

  final Future<Result<List<Product>>> Function() _handler;

  @override
  Future<Result<List<Product>>> getProducts() => _handler();
}

const _products = [
  Product(id: 1, title: 'Headphones', description: 'd1', price: 89.99, category: 'Electronics', imageUrl: ''),
  Product(id: 2, title: 'Smart Watch', description: 'd2', price: 129.5, category: 'Electronics', imageUrl: ''),
  Product(id: 3, title: 'Running Shoes', description: 'd3', price: 64, category: 'Fashion', imageUrl: ''),
];

void main() {
  testWidgets('shows a loading indicator, then the product list', (tester) async {
    final completer = Completer<Result<List<Product>>>();

    await tester.pumpWidget(
      CatalogApp(repository: _FakeRepository(() => completer.future)),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ProductTile), findsNothing);

    completer.complete(const Success<List<Product>>(_products));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(ProductTile), findsNWidgets(3));
    expect(find.text('Headphones'), findsOneWidget);
    expect(find.text('\$89.99'), findsOneWidget);
  });

  testWidgets('shows an error message and recovers on Retry', (tester) async {
    var shouldFail = true;

    await tester.pumpWidget(
      CatalogApp(
        repository: _FakeRepository(() async {
          return shouldFail
              ? const FailureResult<List<Product>>(
                  NetworkFailure('No internet connection'),
                )
              : const Success<List<Product>>(_products);
        }),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(ProductTile), findsNothing);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection'), findsNothing);
    expect(find.byType(ProductTile), findsNWidgets(3));
  });
}
