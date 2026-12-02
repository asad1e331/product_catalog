import 'package:flutter/foundation.dart';

import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';
import 'package:product_catalog/features/catalog/domain/usecases/get_products.dart';

enum ProductStatus { initial, loading, success, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider({required GetProducts getProducts})
      : _getProducts = getProducts;

  final GetProducts _getProducts;

  ProductStatus _status = ProductStatus.initial;
  List<Product> _products = const [];
  String? _errorMessage;
  bool _disposed = false;

  ProductStatus get status => _status;
  List<Product> get products => _products;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ProductStatus.loading;

  Future<void> fetchProducts() async {
    if (isLoading) return;

    _status = ProductStatus.loading;
    _errorMessage = null;
    _notify();

    final result = await _getProducts();

    switch (result) {
      case Success(:final data):
        _products = data;
        _status = ProductStatus.success;
      case FailureResult(:final failure):
        _errorMessage = failure.message;
        _status = ProductStatus.error;
    }
    _notify();
  }

  // Request ke dauran screen band ho jaye to dispose ke baad notify crash na kare.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
