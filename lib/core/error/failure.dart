sealed class Failure {
  const Failure();

  String get messageKey => switch (this) {
    Offline() => 'common.error_offline',
    Server() => 'common.error_server',
    Unauthorized() => 'common.error_unauthorized',
    Forbidden() => 'common.error_forbidden',
    NotFound() => 'common.error_not_found',
    Conflict() => 'common.error_conflict',
    Validation() => 'common.error_validation',
    Unknown() => 'common.error_generic',
  };
}

final class Offline extends Failure {
  const Offline();
}

final class Server extends Failure {
  const Server([this.statusCode]);

  final int? statusCode;
}

final class Unauthorized extends Failure {
  const Unauthorized();
}

final class Forbidden extends Failure {
  const Forbidden();
}

final class NotFound extends Failure {
  const NotFound();
}

final class Conflict extends Failure {
  const Conflict();
}

final class Validation extends Failure {
  Validation(Map<String, String> errors)
    : fieldErrors = Map.unmodifiable(errors);

  final Map<String, String> fieldErrors;
}

final class Unknown extends Failure {
  const Unknown([this.cause, this.stackTrace]);

  final Object? cause;
  final StackTrace? stackTrace;
}
