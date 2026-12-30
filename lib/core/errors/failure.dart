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

/// Some of the code's boxes are empty (checked before sending).
final class IncompleteCodeFailure extends Failure {
  const IncompleteCodeFailure();
}

/// The account is suspended, or was deleted and its email isn't free until the nightly erase. Never says which.
final class EmailUnavailableFailure extends Failure {
  const EmailUnavailableFailure();
}

/// The email and password don't go together. Never says which one is wrong.
final class WrongPasswordFailure extends Failure {
  const WrongPasswordFailure();
}

/// A new password that doesn't meet every rule on the screen (checked before sending).
final class PasswordRulesFailure extends Failure {
  const PasswordRulesFailure();
}

/// The server found a new password too weak, or on a list of leaked ones.
final class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure();
}

/// The new password is the one they already have.
final class SamePasswordFailure extends Failure {
  const SamePasswordFailure();
}

/// They signed in too long ago to change a password.
final class SignInAgainFailure extends Failure {
  const SignInAgainFailure();
}

final class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure();
}

/// A field the server rejected.
enum ProfileField {
  firstName,
  birthday,
  under18,
  labels,
  gender,
  height,
  city,
  photos,
  interests,
  prompts,
  meet,
  ageRange,
  lookingFor,
  bio,
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.field, {this.wordNotAllowed = false});
  final ProfileField field;

  /// The text has a word the server's filter refuses, rather than being the wrong length or shape.
  final bool wordNotAllowed;
}

/// Something about a duo, invite or color the server refused (slice 2 RPC guards).
enum DuoProblem {
  /// More than 10 invite codes tried in an hour (`54000` from `accept_invite`).
  tooManyCodeTries,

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

  /// The duo name has a word the server's filter refuses.
  nameNotAllowed,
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

  /// Discover has no location for me (`22023` "location needed").
  locationNeeded,
}

final class MatchingFailure extends Failure {
  const MatchingFailure(this.problem);
  final MatchingProblem problem;
}

/// Something about sharing a location that the device or the server couldn't do.
enum LocationProblem {
  /// The device couldn't say where it is.
  unavailable,

  /// The location changed less than 15 minutes ago (`update_location` returned false).
  tooSoon,

  /// The person said no to sharing it, or location is off for the phone.
  denied,

  /// No place has the city's name, or the lookup couldn't be reached.
  cityNotFound,
}

final class LocationFailure extends Failure {
  const LocationFailure(this.problem);
  final LocationProblem problem;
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
  /// More than 3 exports in a day (`54000`).
  dailyExportLimit,
}

final class AccountFailure extends Failure {
  const AccountFailure(this.problem);
  final AccountProblem problem;
}

/// Something about a photo the device or the server refused (slice 10).
enum PhotoProblem {
  /// Already 6 photos (`23514`).
  tooMany,

  /// More than 20 uploads in a day (`54000`).
  dailyLimit,

  /// The file was not accepted: not an image, too large, or not uploaded (`22023`, Storage 4xx).
  invalid,

  /// The photo is gone, or was never mine (`42501` "photo not found").
  notFound,

  /// The person said no to camera or photo library access.
  accessDenied,
}

final class PhotoFailure extends Failure {
  const PhotoFailure(this.problem);
  final PhotoProblem problem;
}

/// The profile was saved during setup, but [cause] stopped one of the chosen photos from uploading.
final class PhotosNotSavedFailure extends Failure {
  const PhotosNotSavedFailure(this.cause);
  final Failure cause;
}

/// The server needs a passed device check before a profile can be made (`42501` "device not verified"), or the
/// device check itself failed (attest-device 403).
final class DeviceNotVerifiedFailure extends Failure {
  const DeviceNotVerifiedFailure();
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
