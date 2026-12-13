import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'double dat'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Better dates come in pairs'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grab a friend, match with another pair, and plan a night out together.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeYouTwo.
  ///
  /// In en, this message translates to:
  /// **'You two'**
  String get welcomeYouTwo;

  /// No description provided for @welcomeThemTwo.
  ///
  /// In en, this message translates to:
  /// **'Them two'**
  String get welcomeThemTwo;

  /// No description provided for @welcomeTicket.
  ///
  /// In en, this message translates to:
  /// **'Sat · 7 PM · Tacos & trivia'**
  String get welcomeTicket;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get welcomeLogIn;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your email?'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a 6-digit code. No passwords to remember.'**
  String get signInSubtitle;

  /// No description provided for @signInEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signInEmailLabel;

  /// No description provided for @signInSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send my code'**
  String get signInSendCode;

  /// No description provided for @signInCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get signInCodeTitle;

  /// No description provided for @signInCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to {email}.'**
  String signInCodeSubtitle(String email);

  /// No description provided for @signInCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get signInCodeLabel;

  /// No description provided for @signInVerify.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get signInVerify;

  /// No description provided for @signInUseDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get signInUseDifferentEmail;

  /// No description provided for @signInResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get signInResend;

  /// No description provided for @signInCodeResent.
  ///
  /// In en, this message translates to:
  /// **'New code sent'**
  String get signInCodeResent;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is just you. Every duo you join uses it.'**
  String get profileSubtitle;

  /// No description provided for @profileFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get profileFirstName;

  /// No description provided for @profileBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get profileBirthday;

  /// No description provided for @profileBirthdayHint.
  ///
  /// In en, this message translates to:
  /// **'Pick your birthday'**
  String get profileBirthdayHint;

  /// No description provided for @profileBirthdayHelp.
  ///
  /// In en, this message translates to:
  /// **'Only your age is shown. You need to be 18 or older.'**
  String get profileBirthdayHelp;

  /// No description provided for @profilePronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get profilePronouns;

  /// No description provided for @profileIAm.
  ///
  /// In en, this message translates to:
  /// **'I am'**
  String get profileIAm;

  /// No description provided for @profileInterestedIn.
  ///
  /// In en, this message translates to:
  /// **'Interested in dating'**
  String get profileInterestedIn;

  /// No description provided for @profileAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Age range'**
  String get profileAgeRange;

  /// No description provided for @profileAgeRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max}'**
  String profileAgeRangeValue(int min, int max);

  /// No description provided for @profileAdd.
  ///
  /// In en, this message translates to:
  /// **'+ Add'**
  String get profileAdd;

  /// No description provided for @profileSelfDescribe.
  ///
  /// In en, this message translates to:
  /// **'+ Self-describe'**
  String get profileSelfDescribe;

  /// No description provided for @profileAddPronounsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your pronouns'**
  String get profileAddPronounsTitle;

  /// No description provided for @profileSelfDescribeTitle.
  ///
  /// In en, this message translates to:
  /// **'Describe your gender'**
  String get profileSelfDescribeTitle;

  /// No description provided for @profileAddDone.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileAddDone;

  /// No description provided for @profileCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileCancel;

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @genderWoman.
  ///
  /// In en, this message translates to:
  /// **'Woman'**
  String get genderWoman;

  /// No description provided for @genderMan.
  ///
  /// In en, this message translates to:
  /// **'Man'**
  String get genderMan;

  /// No description provided for @genderNonbinary.
  ///
  /// In en, this message translates to:
  /// **'Nonbinary'**
  String get genderNonbinary;

  /// No description provided for @datingWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get datingWomen;

  /// No description provided for @datingMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get datingMen;

  /// No description provided for @datingNonbinary.
  ///
  /// In en, this message translates to:
  /// **'Nonbinary people'**
  String get datingNonbinary;

  /// No description provided for @datingEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get datingEveryone;

  /// No description provided for @meTitle.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get meTitle;

  /// No description provided for @meEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get meEditProfile;

  /// No description provided for @meSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get meSignOut;

  /// No description provided for @meInterestedIn.
  ///
  /// In en, this message translates to:
  /// **'Interested in'**
  String get meInterestedIn;

  /// No description provided for @meAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Looking for ages {min}–{max}'**
  String meAgeRange(int min, int max);

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Double Dat. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter an email like name@example.com.'**
  String get errorInvalidEmail;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it or send a new one.'**
  String get errorInvalidCode;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute, then try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorFirstName.
  ///
  /// In en, this message translates to:
  /// **'Enter your first name (up to 40 characters).'**
  String get errorFirstName;

  /// No description provided for @errorBirthday.
  ///
  /// In en, this message translates to:
  /// **'Pick your birthday.'**
  String get errorBirthday;

  /// No description provided for @errorUnder18.
  ///
  /// In en, this message translates to:
  /// **'You need to be 18 or older to use Double Dat.'**
  String get errorUnder18;

  /// No description provided for @errorLabel.
  ///
  /// In en, this message translates to:
  /// **'Keep it between 1 and 40 characters.'**
  String get errorLabel;

  /// No description provided for @errorAgeRange.
  ///
  /// In en, this message translates to:
  /// **'Pick an age range between 18 and 99.'**
  String get errorAgeRange;

  /// No description provided for @errorNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been signed out. Sign in again to continue.'**
  String get errorNotSignedIn;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Try again.'**
  String get errorUnknown;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
