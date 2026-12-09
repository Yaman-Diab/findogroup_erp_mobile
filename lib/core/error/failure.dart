sealed class Failure {
  const Failure();
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(this.cause, this.stackTrace);

  final Object cause;
  final StackTrace stackTrace;
}
