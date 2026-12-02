import 'package:product_catalog/core/error/exceptions.dart';
import 'package:product_catalog/core/error/failures.dart';
import 'package:product_catalog/core/utils/result.dart';
import 'package:product_catalog/features/catalog/data/datasources/product_remote_data_source.dart';
import 'package:product_catalog/features/catalog/domain/entities/product.dart';
import 'package:product_catalog/features/catalog/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl({required this.remoteDataSource});

  final ProductRemoteDataSource remoteDataSource;

  @override
  Future<Result<List<Product>>> getProducts() async {
    try {
      final models = await remoteDataSource.fetchProducts();
      return Success<List<Product>>(models);
    } on NetworkException catch (e) {
      return FailureResult(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return FailureResult(ParsingFailure(e.message));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
