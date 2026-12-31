import 'package:dayora/core/domain/result/app_failure.dart';

/// Explicit success/failure container. Domain/application code must not throw
/// for expected business outcomes; return [FailureResult] instead.
sealed class Result<T, E extends AppFailure> {
  const Result();

  bool get isSuccess => this is Success<T, E>;
  bool get isFailure => this is FailureResult<T, E>;

  R when<R>({
    required R Function(T value) success,
    required R Function(E failure) failure,
  }) {
    final self = this;
    return switch (self) {
      Success<T, E>(:final value) => success(value),
      FailureResult<T, E>(failure: final f) => failure(f),
    };
  }

  Result<R, E> map<R>(R Function(T value) transform) {
    final self = this;
    return switch (self) {
      Success<T, E>(:final value) => Success<R, E>(transform(value)),
      FailureResult<T, E>(failure: final f) => FailureResult<R, E>(f),
    };
  }

  T? get valueOrNull => switch (this) {
        Success<T, E>(:final value) => value,
        FailureResult<T, E>() => null,
      };

  E? get failureOrNull => switch (this) {
        Success<T, E>() => null,
        FailureResult<T, E>(failure: final f) => f,
      };
}

final class Success<T, E extends AppFailure> extends Result<T, E> {
  const Success(this.value);
  final T value;
}

final class FailureResult<T, E extends AppFailure> extends Result<T, E> {
  const FailureResult(this.failure);
  final E failure;
}
