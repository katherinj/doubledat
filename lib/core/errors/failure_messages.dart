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
  UnknownFailure() => l10n.errorUnknown,
};
