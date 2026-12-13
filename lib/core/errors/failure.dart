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

/// Something about a group chat the server refused (slice 7 RPC guards).
enum ChatProblem {
  /// The match ended, or it was never mine (`42501` "match not found").
  matchGone,

  /// Empty or over 2,000 characters (`22023`).
  invalidMessage,

  /// More than 30 messages in a minute (`54000`).
  slowDown,
}

final class ChatFailure extends Failure {
  const ChatFailure(this.problem);
  final ChatProblem problem;
}

/// Something about a report, unmatch or leaving a duo the server refused (slice 8 RPC guards).
enum SafetyProblem {
  /// The duo, person, message or match is gone, or was never visible to me.
  notFound,

  /// An unknown reason, or details over 1,000 characters (`22023`).
  invalidReport,

  /// More than 10 reports in a day (`54000`).
  dailyLimit,
}

final class SafetyFailure extends Failure {
  const SafetyFailure(this.problem);
  final SafetyProblem problem;
}

/// Something about deleting or exporting an account the server refused (slice 9 RPC guards).
enum AccountProblem {
  /// The last sign-in is more than 10 minutes old (`42501` "recent sign-in required").
  reauthRequired,

  /// More than 3 exports in a day (`54000`).
  dailyExportLimit,
}

final class AccountFailure extends Failure {
  const AccountFailure(this.problem);
  final AccountProblem problem;
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
