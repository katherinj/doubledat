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

/// Something about a duo, invite or color the server refused (slice 2 RPC guards).
enum DuoProblem {
  youHaveThreeDuos,
  friendHasThreeDuos,
  tooManyOpenInvites,
  dailyInviteLimit,
  inviteInvalid,
  inviteUsed,
  inviteExpired,
  ownInvite,
  alreadyADuo,
  notFound,
  onlyInviterCanSetUp,
  alreadySetUp,
  nameTooLong,
  colorTaken,
  colorLocked,
}

final class DuoFailure extends Failure {
  const DuoFailure(this.problem);
  final DuoProblem problem;
}

/// Something about Discover, a like or a match the server refused (slice 4 RPC guards).
enum MatchingProblem {
  /// The daily card or like limit (`54000`).
  dailyLimit,
  duoNotActive,
  duoNotFound,
  alreadyLiked,
  alreadyMatched,
  likeNotFound,
  notYourDecision,
  vetoWindowClosed,
}

final class MatchingFailure extends Failure {
  const MatchingFailure(this.problem);
  final MatchingProblem problem;
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
