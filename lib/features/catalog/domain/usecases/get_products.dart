import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';
import 'package:product_catalog/features/catalog/domain/repositories/product_repository.dart';

class GetProducts {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  Future<Result<List<Product>>> call() => _repository.getProducts();
}
