/// One sealed error type for the whole app (FLUTTER_ARCHITECTURE.md §7).
///
/// Repositories throw a [Failure]; Cubits catch it and put it in state. The
/// [message] is shown to the user verbatim — the server already localises it
/// through `X-Locale`.
sealed class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// 401 — sign out once and go to sign-in.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// 403 — show the message, hide the action.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message);
}

/// 404 — the record is gone or not visible.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// 409 — somebody saved the record after it was opened; reload.
class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// 422 — field errors keyed by field name, plus a general [message].
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.errors = const {}});
  final Map<String, List<String>> errors;

  String? firstError(String field) {
    final list = errors[field];
    return (list == null || list.isEmpty) ? null : list.first;
  }
}

/// Timeout / no connection.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}
