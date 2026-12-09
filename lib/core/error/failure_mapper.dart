import 'dart:async';
import 'dart:io';

import 'package:findo_erp/core/error/failure.dart';

abstract final class FailureMapper {
  static Failure fromException(Object cause, StackTrace trace) {
    return switch (cause) {
      SocketException() || TimeoutException() => const Offline(),
      _ => Unknown(cause, trace),
    };
  }

  static Failure fromStatus(
    int statusCode, {
    Map<String, String> fieldErrors = const {},
  }) {
    return switch (statusCode) {
      401 => const Unauthorized(),
      403 => const Forbidden(),
      404 => const NotFound(),
      409 => const Conflict(),
      422 => Validation(fieldErrors),
      >= 500 => Server(statusCode),
      _ => const Unknown(),
    };
  }
}
