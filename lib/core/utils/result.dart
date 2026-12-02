import 'package:product_catalog/core/error/failures.dart';

/// Chhota sa Either-style type (extra package ke baghair).
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
