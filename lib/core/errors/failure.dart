/// Typed failures. Repositories convert exceptions into these; screens map them to
/// friendly copy. Raw exception or database text never reaches the UI.
sealed class Failure implements Exception {
  const Failure();
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class NotSignedInFailure extends Failure {
  const NotSignedInFailure();
}

/// The email doesn't look like an email (checked before sending).
final class InvalidEmailFailure extends Failure {
  const InvalidEmailFailure();
}

final class InvalidCodeFailure extends Failure {
  const InvalidCodeFailure();
}

final class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure();
}

/// A field the server rejected.
enum ProfileField { firstName, birthday, under18, labels, ageRange }

final class ValidationFailure extends Failure {
  const ValidationFailure(this.field);
  final ProfileField field;
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
