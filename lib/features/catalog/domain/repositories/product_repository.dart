import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';

/// Contract. Aage chal kar offline (local DB) wali implementation
/// isi interface ke peeche add hogi, UI ko change nahi karna paray ga.
abstract class ProductRepository {
  Future<Result<List<Product>>> getProducts();
}
