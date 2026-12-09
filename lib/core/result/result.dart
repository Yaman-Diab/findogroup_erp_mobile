import 'dart:async';

import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/error/failure_mapper.dart';

sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}

Future<Result<T>> guard<T>(FutureOr<T> Function() operation) async {
  try {
    return Ok<T>(await operation());
  } on Exception catch (cause, stackTrace) {
    return Err<T>(FailureMapper.fromException(cause, stackTrace));
  }
}
