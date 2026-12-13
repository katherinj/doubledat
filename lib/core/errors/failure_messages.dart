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
  UnknownFailure() => l10n.errorUnknown,
};
