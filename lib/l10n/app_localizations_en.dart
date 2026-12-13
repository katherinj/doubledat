// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'double dat';

  @override
  String get welcomeTitle => 'Better dates come in pairs';

  @override
  String get welcomeSubtitle => 'Grab a friend, match with another pair, and plan a night out together.';

  @override
  String get welcomeYouTwo => 'You two';

  @override
  String get welcomeThemTwo => 'Them two';

  @override
  String get welcomeTicket => 'Sat · 7 PM · Tacos & trivia';

  @override
  String get welcomeGetStarted => 'Get started';

  @override
  String get welcomeLogIn => 'Log in';

  @override
  String get signInTitle => 'What\'s your email?';

  @override
  String get signInSubtitle => 'We\'ll send you a 6-digit code. No passwords to remember.';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInSendCode => 'Send my code';

  @override
  String get signInCodeTitle => 'Check your email';

  @override
  String signInCodeSubtitle(String email) {
    return 'Enter the 6-digit code we sent to $email.';
  }

  @override
  String get signInCodeLabel => 'Code';

  @override
  String get signInVerify => 'Continue';

  @override
  String get signInUseDifferentEmail => 'Use a different email';

  @override
  String get signInResend => 'Send a new code';

  @override
  String get signInCodeResent => 'New code sent';

  @override
  String get back => 'Back';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get profileSubtitle => 'This is just you. Every duo you join uses it.';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileBirthday => 'Birthday';

  @override
  String get profileBirthdayHint => 'Pick your birthday';

  @override
  String get profileBirthdayHelp => 'Only your age is shown. You need to be 18 or older.';

  @override
  String get profilePronouns => 'Pronouns';

  @override
  String get profileIAm => 'I am';

  @override
  String get profileInterestedIn => 'Interested in dating';

  @override
  String get profileAgeRange => 'Age range';

  @override
  String profileAgeRangeValue(int min, int max) {
    return '$min–$max';
  }

  @override
  String get profileAdd => '+ Add';

  @override
  String get profileSelfDescribe => '+ Self-describe';

  @override
  String get profileAddPronounsTitle => 'Add your pronouns';

  @override
  String get profileSelfDescribeTitle => 'Describe your gender';

  @override
  String get profileAddDone => 'Add';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileSave => 'Save profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get genderWoman => 'Woman';

  @override
  String get genderMan => 'Man';

  @override
  String get genderNonbinary => 'Nonbinary';

  @override
  String get datingWomen => 'Women';

  @override
  String get datingMen => 'Men';

  @override
  String get datingNonbinary => 'Nonbinary people';

  @override
  String get datingEveryone => 'Everyone';

  @override
  String get meTitle => 'Me';

  @override
  String get meEditProfile => 'Edit profile';

  @override
  String get meSignOut => 'Sign out';

  @override
  String get meInterestedIn => 'Interested in';

  @override
  String meAgeRange(int min, int max) {
    return 'Looking for ages $min–$max';
  }

  @override
  String get loading => 'Loading';

  @override
  String get tryAgain => 'Try again';

  @override
  String get errorNetwork => 'We couldn\'t reach Double Dat. Check your connection and try again.';

  @override
  String get errorInvalidEmail => 'Enter an email like name@example.com.';

  @override
  String get errorInvalidCode => 'That code didn\'t work. Check it or send a new one.';

  @override
  String get errorTooManyRequests => 'Too many tries. Wait a minute, then try again.';

  @override
  String get errorFirstName => 'Enter your first name (up to 40 characters).';

  @override
  String get errorBirthday => 'Pick your birthday.';

  @override
  String get errorUnder18 => 'You need to be 18 or older to use Double Dat.';

  @override
  String get errorLabel => 'Keep it between 1 and 40 characters.';

  @override
  String get errorAgeRange => 'Pick an age range between 18 and 99.';

  @override
  String get errorNotSignedIn => 'You\'ve been signed out. Sign in again to continue.';

  @override
  String get errorUnknown => 'Something went wrong on our side. Try again.';
}
