import 'package:pic_color/core/error/failure.dart';

/// Wraps every repository/use-case return value. Always unwrap with [fold] —
/// never inspect the subtype directly.
sealed class ApiResult<T> {
  const ApiResult();

  const factory ApiResult.success(T data) = ApiSuccess<T>;
  const factory ApiResult.failure(Failure failure) = ApiFailureResult<T>;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    final self = this;
    if (self is ApiSuccess<T>) return onSuccess(self.data);
    return onFailure((self as ApiFailureResult<T>).failure);
  }
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiFailureResult<T> extends ApiResult<T> {
  final Failure failure;
  const ApiFailureResult(this.failure);
}
