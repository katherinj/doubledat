import '../../l10n/app_localizations.dart';
import 'failure.dart';

/// Friendly, user-facing text for each failure.
String failureMessage(AppLocalizations l10n, Failure failure) => switch (failure) {
  NetworkFailure() => l10n.errorNetwork,
  NotSignedInFailure() => l10n.errorNotSignedIn,
  InvalidEmailFailure() => l10n.errorInvalidEmail,
  InvalidCodeFailure() => l10n.errorInvalidCode,
  TooManyRequestsFailure() => l10n.errorTooManyRequests,
  ValidationFailure(field: ProfileField.firstName) => l10n.errorFirstName,
  ValidationFailure(field: ProfileField.birthday) => l10n.errorBirthday,
  ValidationFailure(field: ProfileField.under18) => l10n.errorUnder18,
  ValidationFailure(field: ProfileField.labels) => l10n.errorLabel,
  ValidationFailure(field: ProfileField.ageRange) => l10n.errorAgeRange,
  DuoFailure(:final problem) => switch (problem) {
    DuoProblem.youHaveThreeDuos => l10n.errorYouHaveThreeDuos,
    DuoProblem.friendHasThreeDuos => l10n.errorFriendHasThreeDuos,
    DuoProblem.tooManyOpenInvites => l10n.errorTooManyOpenInvites,
    DuoProblem.dailyInviteLimit => l10n.errorDailyInviteLimit,
    DuoProblem.inviteInvalid => l10n.errorInviteInvalid,
    DuoProblem.inviteUsed => l10n.errorInviteUsed,
    DuoProblem.inviteExpired => l10n.errorInviteExpired,
    DuoProblem.ownInvite => l10n.errorOwnInvite,
    DuoProblem.alreadyADuo => l10n.errorAlreadyADuo,
    DuoProblem.notFound => l10n.errorDuoNotFound,
    DuoProblem.onlyInviterCanSetUp => l10n.errorOnlyInviterCanSetUp,
    DuoProblem.alreadySetUp => l10n.errorAlreadySetUp,
    DuoProblem.nameTooLong => l10n.errorDuoNameTooLong,
    DuoProblem.colorTaken => l10n.errorColorTaken,
    DuoProblem.colorLocked => l10n.errorColorLocked,
  },
  MatchingFailure(:final problem) => switch (problem) {
    MatchingProblem.dailyLimit => l10n.errorDailyLimit,
    MatchingProblem.duoNotActive => l10n.errorDuoNotActive,
    MatchingProblem.duoNotFound => l10n.errorDuoGone,
    MatchingProblem.alreadyLiked => l10n.errorAlreadyLiked,
    MatchingProblem.alreadyMatched => l10n.errorAlreadyMatched,
    MatchingProblem.likeNotFound => l10n.errorLikeGone,
    MatchingProblem.notYourDecision => l10n.errorNotYourDecision,
    MatchingProblem.vetoWindowClosed => l10n.errorVetoClosed,
  },
  ChatFailure(:final problem) => switch (problem) {
    ChatProblem.matchGone => l10n.errorChatGone,
    ChatProblem.invalidMessage => l10n.errorMessageLength,
    ChatProblem.slowDown => l10n.errorChatSlowDown,
  },
  SafetyFailure(:final problem) => switch (problem) {
    SafetyProblem.notFound => l10n.errorSafetyGone,
    SafetyProblem.invalidReport => l10n.errorReportInvalid,
    SafetyProblem.dailyLimit => l10n.errorReportLimit,
  },
  UnknownFailure() => l10n.errorUnknown,
};
