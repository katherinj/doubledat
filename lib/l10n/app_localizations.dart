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

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Two Friends. Two Strangers\nOne Date'**
  String get welcomeTagline;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get welcomeSignIn;

  /// No description provided for @welcomeLegal.
  ///
  /// In en, this message translates to:
  /// **'By tapping Create an account or Sign in, you agree to our {terms}. Learn how we process your data in our {privacy} and {cookies}.'**
  String welcomeLegal(String terms, String privacy, String cookies);

  /// No description provided for @welcomeTermsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get welcomeTermsLink;

  /// No description provided for @welcomePrivacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get welcomePrivacyLink;

  /// No description provided for @welcomeCookiesLink.
  ///
  /// In en, this message translates to:
  /// **'Cookies Policy'**
  String get welcomeCookiesLink;

  /// No description provided for @errorLinkNotOpened.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open that page. Try again.'**
  String get errorLinkNotOpened;

  /// No description provided for @passwordSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get passwordSignInTitle;

  /// No description provided for @passwordSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email and password.'**
  String get passwordSignInSubtitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get passwordConfirm;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @passwordForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get passwordForgot;

  /// No description provided for @passwordForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a code, then you can pick a new password.'**
  String get passwordForgotSubtitle;

  /// No description provided for @passwordForgotCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, we sent it a 6-digit code. Type it in below.'**
  String passwordForgotCodeSubtitle(String email);

  /// No description provided for @passwordSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get passwordSetTitle;

  /// No description provided for @passwordSetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll use it with your email to sign in.'**
  String get passwordSetSubtitle;

  /// No description provided for @passwordRuleLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters'**
  String passwordRuleLength(int count);

  /// No description provided for @passwordRuleCommon.
  ///
  /// In en, this message translates to:
  /// **'Not a common password'**
  String get passwordRuleCommon;

  /// No description provided for @passwordRuleMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordRuleMatch;

  /// No description provided for @passwordPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Double Dat will never ask for your password by text, email or DM.'**
  String get passwordPrivacy;

  /// No description provided for @passwordTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: use a password you don\'t use for any other app.'**
  String get passwordTip;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match. Try again, or tap Forgot your password.'**
  String get errorWrongPassword;

  /// No description provided for @errorPasswordRules.
  ///
  /// In en, this message translates to:
  /// **'Your password needs to check off everything on the list.'**
  String get errorPasswordRules;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too easy to guess. Try a different one.'**
  String get errorWeakPassword;

  /// No description provided for @errorSamePassword.
  ///
  /// In en, this message translates to:
  /// **'That\'s already your password. Pick a new one.'**
  String get errorSamePassword;

  /// No description provided for @errorSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'It\'s been a while since you signed in. Go back and get a new code.'**
  String get errorSignInAgain;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your email?'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a code to confirm it. We only email you about your account.'**
  String get signInSubtitle;

  /// No description provided for @signInEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signInEmailLabel;

  /// No description provided for @signInSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get signInSendCode;

  /// No description provided for @signInCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get signInCodeTitle;

  /// No description provided for @signInCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Type it in below.'**
  String signInCodeSubtitle(String email);

  /// No description provided for @signInCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get signInCodeLabel;

  /// No description provided for @signInVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get signInVerify;

  /// No description provided for @signInUseDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Wrong email? Change it'**
  String get signInUseDifferentEmail;

  /// No description provided for @signInResend.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get a code? Resend code'**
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

  /// No description provided for @profilePronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get profilePronouns;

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

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @profileBio.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get profileBio;

  /// No description provided for @profileBioHint.
  ///
  /// In en, this message translates to:
  /// **'A line or two about you. Optional.'**
  String get profileBioHint;

  /// No description provided for @profileSkipPhotos.
  ///
  /// In en, this message translates to:
  /// **'Skip photos for now'**
  String get profileSkipPhotos;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Changes show on every duo you\'re in.'**
  String get profileEditSubtitle;

  /// No description provided for @profileEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileEditSave;

  /// No description provided for @hiddenNeedsYourPhoto.
  ///
  /// In en, this message translates to:
  /// **'Other duos can\'t see you two until you add a photo.'**
  String get hiddenNeedsYourPhoto;

  /// No description provided for @hiddenNeedsFriendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Other duos can\'t see you two until {name} adds a photo.'**
  String hiddenNeedsFriendPhoto(String name);

  /// No description provided for @hiddenAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get hiddenAddPhoto;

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
  /// **'Open to everyone'**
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

  /// No description provided for @errorIncompleteCode.
  ///
  /// In en, this message translates to:
  /// **'Fill in all 6 numbers.'**
  String get errorIncompleteCode;

  /// No description provided for @errorEmailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This email can\'t be used right now. If you just deleted your account, try again in a day.'**
  String get errorEmailUnavailable;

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
  /// **'Enter your birthday as month, day and year.'**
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

  /// No description provided for @errorBio.
  ///
  /// In en, this message translates to:
  /// **'Keep your bio to 300 characters or fewer.'**
  String get errorBio;

  /// No description provided for @errorWordNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That has a word we don\'t allow. Try saying it another way.'**
  String get errorWordNotAllowed;

  /// No description provided for @errorLabelNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'One of your pronouns or identity labels has a word we don\'t allow. Try another one.'**
  String get errorLabelNotAllowed;

  /// No description provided for @errorPhotosNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your profile is saved, but a photo didn\'t upload. Try again, or skip it and add photos later from Me.'**
  String get errorPhotosNotSaved;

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

  /// No description provided for @errorDeviceNotVerified.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this phone is running the Double Dat app. Update the app from the App Store or Google Play, then try again.'**
  String get errorDeviceNotVerified;

  /// No description provided for @tabDuos.
  ///
  /// In en, this message translates to:
  /// **'Duos'**
  String get tabDuos;

  /// No description provided for @tabMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tabMe;

  /// No description provided for @duosTitle.
  ///
  /// In en, this message translates to:
  /// **'Your duos'**
  String get duosTitle;

  /// No description provided for @duosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3'**
  String duosCount(int count);

  /// No description provided for @duosEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your first duo'**
  String get duosEmptyTitle;

  /// No description provided for @duosEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a friend to go on double dates with. Each duo gets its own color, and making one unlocks it for your whole app.'**
  String get duosEmptyBody;

  /// No description provided for @duosMakeDuo.
  ///
  /// In en, this message translates to:
  /// **'Make a duo'**
  String get duosMakeDuo;

  /// No description provided for @duosHaveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a code? Join a friend\'s duo'**
  String get duosHaveCode;

  /// No description provided for @duosPairName.
  ///
  /// In en, this message translates to:
  /// **'You & {name}'**
  String duosPairName(String name);

  /// No description provided for @duosYourFriend.
  ///
  /// In en, this message translates to:
  /// **'your friend'**
  String get duosYourFriend;

  /// No description provided for @duosBackgroundBadge.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get duosBackgroundBadge;

  /// No description provided for @duosGroupHangTag.
  ///
  /// In en, this message translates to:
  /// **'Group hang'**
  String get duosGroupHangTag;

  /// No description provided for @duosPendingNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'{name} joined. Name your duo and pick its color.'**
  String duosPendingNeedsYou(String name);

  /// No description provided for @duosPendingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to name your duo and pick its color.'**
  String duosPendingWaiting(String name);

  /// No description provided for @duosSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up duo'**
  String get duosSetUp;

  /// No description provided for @duosMoreSlotTitle.
  ///
  /// In en, this message translates to:
  /// **'Make another duo'**
  String get duosMoreSlotTitle;

  /// No description provided for @duosMoreSlotBody.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend to unlock one more color.'**
  String get duosMoreSlotBody;

  /// No description provided for @makeDuoTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a duo'**
  String get makeDuoTitle;

  /// No description provided for @makeDuoInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get makeDuoInviteTitle;

  /// No description provided for @makeDuoInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Get a code and send it to your friend. When they join with it, you\'ll name your duo and pick its color.'**
  String get makeDuoInviteBody;

  /// No description provided for @makeDuoGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get an invite code'**
  String get makeDuoGetCode;

  /// No description provided for @makeDuoCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your invite code'**
  String get makeDuoCodeLabel;

  /// No description provided for @makeDuoCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get makeDuoCopy;

  /// No description provided for @makeDuoCodeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Invite code {code}'**
  String makeDuoCodeSpoken(String code);

  /// No description provided for @makeDuoCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get makeDuoCopied;

  /// No description provided for @makeDuoExpires.
  ///
  /// In en, this message translates to:
  /// **'Works once. Expires {date}.'**
  String makeDuoExpires(String date);

  /// No description provided for @makeDuoWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your friend to join'**
  String get makeDuoWaiting;

  /// No description provided for @makeDuoCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get makeDuoCheckAgain;

  /// No description provided for @makeDuoNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet. We\'ll check again when you come back to the app.'**
  String get makeDuoNotYet;

  /// No description provided for @makeDuoExpired.
  ///
  /// In en, this message translates to:
  /// **'This code expired.'**
  String get makeDuoExpired;

  /// No description provided for @makeDuoNewCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get makeDuoNewCode;

  /// No description provided for @makeDuoLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'You have 3 duos'**
  String get makeDuoLimitTitle;

  /// No description provided for @makeDuoLimitBody.
  ///
  /// In en, this message translates to:
  /// **'That\'s the most you can have. Leave one to make room for a new friend.'**
  String get makeDuoLimitBody;

  /// No description provided for @makeDuoFriendJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get makeDuoFriendJoined;

  /// No description provided for @makeDuoNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Duo name'**
  String get makeDuoNameLabel;

  /// No description provided for @makeDuoNameHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, like The Taco Twins'**
  String get makeDuoNameHint;

  /// No description provided for @makeDuoColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Pick your duo color'**
  String get makeDuoColorLabel;

  /// No description provided for @makeDuoColorHelp.
  ///
  /// In en, this message translates to:
  /// **'This becomes your duo page\'s color and unlocks it as a background for your whole app.'**
  String get makeDuoColorHelp;

  /// No description provided for @makeDuoColorInUse.
  ///
  /// In en, this message translates to:
  /// **'{color}, already used by another of your duos'**
  String makeDuoColorInUse(String color);

  /// No description provided for @makeDuoPreview.
  ///
  /// In en, this message translates to:
  /// **'{name} · preview'**
  String makeDuoPreview(String name);

  /// No description provided for @makeDuoCreate.
  ///
  /// In en, this message translates to:
  /// **'Create duo + unlock {color}'**
  String makeDuoCreate(String color);

  /// No description provided for @makeDuoPickColor.
  ///
  /// In en, this message translates to:
  /// **'Pick a color first'**
  String get makeDuoPickColor;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a duo'**
  String get joinTitle;

  /// No description provided for @joinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the code your friend sent you.'**
  String get joinBody;

  /// No description provided for @joinCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get joinCodeLabel;

  /// No description provided for @errorTooManyCodeTries.
  ///
  /// In en, this message translates to:
  /// **'That\'s a lot of codes tried. Wait an hour, then try again.'**
  String get errorTooManyCodeTries;

  /// No description provided for @joinCodeHint.
  ///
  /// In en, this message translates to:
  /// **'XO and 6 numbers, like XO482913'**
  String get joinCodeHint;

  /// No description provided for @joinSubmit.
  ///
  /// In en, this message translates to:
  /// **'Join duo'**
  String get joinSubmit;

  /// No description provided for @joinContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get joinContinue;

  /// No description provided for @joinSignedOutHelp.
  ///
  /// In en, this message translates to:
  /// **'We\'ll keep your code while you sign up.'**
  String get joinSignedOutHelp;

  /// No description provided for @joinNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get joinNotNow;

  /// No description provided for @joinJoined.
  ///
  /// In en, this message translates to:
  /// **'You\'re in! {name} will name your duo and pick its color.'**
  String joinJoined(String name);

  /// No description provided for @joinCodeInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Codes are XO and 6 numbers.'**
  String get joinCodeInvalidFormat;

  /// No description provided for @unlockedOverline.
  ///
  /// In en, this message translates to:
  /// **'NEW COLOR'**
  String get unlockedOverline;

  /// No description provided for @unlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'{color} unlocked!'**
  String unlockedTitle(String color);

  /// No description provided for @unlockedBody.
  ///
  /// In en, this message translates to:
  /// **'You and {name} now have your own {color} page. Want {color} across your whole app?'**
  String unlockedBody(String name, String color);

  /// No description provided for @unlockedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 duo colors unlocked'**
  String unlockedCount(int count);

  /// No description provided for @unlockedMakeBackground.
  ///
  /// In en, this message translates to:
  /// **'Make {color} my background'**
  String unlockedMakeBackground(String color);

  /// No description provided for @unlockedKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my background'**
  String get unlockedKeep;

  /// No description provided for @unlockedChangeLater.
  ///
  /// In en, this message translates to:
  /// **'Change it anytime in Me > App background.'**
  String get unlockedChangeLater;

  /// No description provided for @backgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'App background'**
  String get backgroundTitle;

  /// No description provided for @backgroundBody.
  ///
  /// In en, this message translates to:
  /// **'Pick white or any color you\'ve unlocked. Each duo you make unlocks its color, and each match unlocks a mix.'**
  String get backgroundBody;

  /// No description provided for @backgroundFromStart.
  ///
  /// In en, this message translates to:
  /// **'Always yours'**
  String get backgroundFromStart;

  /// No description provided for @backgroundFromDuo.
  ///
  /// In en, this message translates to:
  /// **'Unlocked by you & {name}'**
  String backgroundFromDuo(String name);

  /// No description provided for @backgroundFromMatch.
  ///
  /// In en, this message translates to:
  /// **'Unlocked by a match'**
  String get backgroundFromMatch;

  /// No description provided for @backgroundStillToDiscover.
  ///
  /// In en, this message translates to:
  /// **'STILL TO DISCOVER'**
  String get backgroundStillToDiscover;

  /// No description provided for @backgroundLockedDuo.
  ///
  /// In en, this message translates to:
  /// **'Make a duo in this color to unlock it'**
  String get backgroundLockedDuo;

  /// No description provided for @backgroundLockedMix.
  ///
  /// In en, this message translates to:
  /// **'Match a {a} duo with a {b} duo to unlock it'**
  String backgroundLockedMix(String a, String b);

  /// No description provided for @backgroundLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get backgroundLocked;

  /// No description provided for @backgroundSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get backgroundSelected;

  /// No description provided for @meAppBackground.
  ///
  /// In en, this message translates to:
  /// **'App background'**
  String get meAppBackground;

  /// No description provided for @errorYouHaveThreeDuos.
  ///
  /// In en, this message translates to:
  /// **'You already have 3 duos. Leave one to make a new one.'**
  String get errorYouHaveThreeDuos;

  /// No description provided for @errorFriendHasThreeDuos.
  ///
  /// In en, this message translates to:
  /// **'Your friend already has 3 duos, so they can\'t join another.'**
  String get errorFriendHasThreeDuos;

  /// No description provided for @errorTooManyOpenInvites.
  ///
  /// In en, this message translates to:
  /// **'You have 5 codes waiting. Use one or wait for them to expire.'**
  String get errorTooManyOpenInvites;

  /// No description provided for @errorDailyInviteLimit.
  ///
  /// In en, this message translates to:
  /// **'That\'s enough codes for today. Try again tomorrow.'**
  String get errorDailyInviteLimit;

  /// No description provided for @errorInviteInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t work. Check it with your friend.'**
  String get errorInviteInvalid;

  /// No description provided for @errorInviteUsed.
  ///
  /// In en, this message translates to:
  /// **'That code was already used. Ask your friend for a new one.'**
  String get errorInviteUsed;

  /// No description provided for @errorInviteExpired.
  ///
  /// In en, this message translates to:
  /// **'That code expired. Ask your friend for a new one.'**
  String get errorInviteExpired;

  /// No description provided for @errorOwnInvite.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code. Send it to a friend instead.'**
  String get errorOwnInvite;

  /// No description provided for @errorAlreadyADuo.
  ///
  /// In en, this message translates to:
  /// **'You two are already a duo.'**
  String get errorAlreadyADuo;

  /// No description provided for @errorDuoNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that duo.'**
  String get errorDuoNotFound;

  /// No description provided for @errorOnlyInviterCanSetUp.
  ///
  /// In en, this message translates to:
  /// **'Your friend sent the invite, so they name the duo.'**
  String get errorOnlyInviterCanSetUp;

  /// No description provided for @errorAlreadySetUp.
  ///
  /// In en, this message translates to:
  /// **'This duo is already set up.'**
  String get errorAlreadySetUp;

  /// No description provided for @errorDuoNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the duo name to 40 characters or fewer.'**
  String get errorDuoNameTooLong;

  /// No description provided for @errorDuoNameNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'That duo name has a word we don\'t allow. Try another one.'**
  String get errorDuoNameNotAllowed;

  /// No description provided for @errorColorTaken.
  ///
  /// In en, this message translates to:
  /// **'One of you already has a duo in this color. Pick another.'**
  String get errorColorTaken;

  /// No description provided for @errorColorLocked.
  ///
  /// In en, this message translates to:
  /// **'That color isn\'t unlocked yet.'**
  String get errorColorLocked;

  /// No description provided for @tabDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get tabDiscover;

  /// No description provided for @tabInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get tabInbox;

  /// Two first names, e.g. a duo without a name.
  ///
  /// In en, this message translates to:
  /// **'{first} & {second}'**
  String duoPairName(String first, String second);

  /// No description provided for @errorDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'That\'s everyone for today. Come back tomorrow for more duos.'**
  String get errorDailyLimit;

  /// No description provided for @errorDuoNotActive.
  ///
  /// In en, this message translates to:
  /// **'This duo is paused, so it can\'t see or like other duos right now.'**
  String get errorDuoNotActive;

  /// No description provided for @errorDuoGone.
  ///
  /// In en, this message translates to:
  /// **'That duo isn\'t available anymore.'**
  String get errorDuoGone;

  /// No description provided for @errorAlreadyLiked.
  ///
  /// In en, this message translates to:
  /// **'Your duo already liked them.'**
  String get errorAlreadyLiked;

  /// No description provided for @errorAlreadyMatched.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already matched with them.'**
  String get errorAlreadyMatched;

  /// No description provided for @errorLikeGone.
  ///
  /// In en, this message translates to:
  /// **'That like isn\'t waiting anymore.'**
  String get errorLikeGone;

  /// No description provided for @errorNotYourDecision.
  ///
  /// In en, this message translates to:
  /// **'Your friend decides on likes you make.'**
  String get errorNotYourDecision;

  /// No description provided for @errorVetoClosed.
  ///
  /// In en, this message translates to:
  /// **'The 24 hours are up, so this one is already decided.'**
  String get errorVetoClosed;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover duos'**
  String get discoverTitle;

  /// No description provided for @discoverSwipingAs.
  ///
  /// In en, this message translates to:
  /// **'SWIPING AS'**
  String get discoverSwipingAs;

  /// No description provided for @discoverWithFriend.
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String discoverWithFriend(String name);

  /// Screen reader label for a duo switcher pill.
  ///
  /// In en, this message translates to:
  /// **'Swipe as your duo with {name}'**
  String discoverSwipingAsLabel(String name);

  /// No description provided for @discoverMiles.
  ///
  /// In en, this message translates to:
  /// **'{miles} mi'**
  String discoverMiles(int miles);

  /// No description provided for @discoverMember.
  ///
  /// In en, this message translates to:
  /// **'{name} {age}'**
  String discoverMember(String name, int age);

  /// No description provided for @discoverGroupHang.
  ///
  /// In en, this message translates to:
  /// **'Open to group hangs'**
  String get discoverGroupHang;

  /// No description provided for @discoverPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get discoverPass;

  /// No description provided for @discoverLike.
  ///
  /// In en, this message translates to:
  /// **'Like as a duo'**
  String get discoverLike;

  /// No description provided for @discoverLiked.
  ///
  /// In en, this message translates to:
  /// **'Liked! {name} has 24 hours to OK it.'**
  String discoverLiked(String name);

  /// No description provided for @discoverPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed. They won\'t show up again for a while.'**
  String get discoverPassed;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No more duos nearby right now'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New duos join every day. Check back soon.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverLookAgain.
  ///
  /// In en, this message translates to:
  /// **'Look again'**
  String get discoverLookAgain;

  /// No description provided for @discoverNoDuoTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a duo to start discovering'**
  String get discoverNoDuoTitle;

  /// No description provided for @discoverNoDuoBody.
  ///
  /// In en, this message translates to:
  /// **'You and a friend browse other duos together. Once your duo is set up, it shows up here.'**
  String get discoverNoDuoBody;

  /// No description provided for @discoverLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'That\'s all for today'**
  String get discoverLimitTitle;

  /// No description provided for @discoverLimitBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve seen today\'s duos. Come back tomorrow for more.'**
  String get discoverLimitBody;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inboxTitle;

  /// No description provided for @inboxNeedsYourOk.
  ///
  /// In en, this message translates to:
  /// **'NEEDS YOUR OK'**
  String get inboxNeedsYourOk;

  /// No description provided for @inboxHoursLeft.
  ///
  /// In en, this message translates to:
  /// **'{hours}h left'**
  String inboxHoursLeft(int hours);

  /// No description provided for @inboxFriendLiked.
  ///
  /// In en, this message translates to:
  /// **'{friend} liked {duo}.'**
  String inboxFriendLiked(String friend, String duo);

  /// No description provided for @inboxGoesThrough.
  ///
  /// In en, this message translates to:
  /// **'It goes through unless you veto.'**
  String get inboxGoesThrough;

  /// No description provided for @inboxVeto.
  ///
  /// In en, this message translates to:
  /// **'Veto'**
  String get inboxVeto;

  /// No description provided for @inboxImIn.
  ///
  /// In en, this message translates to:
  /// **'I\'m in'**
  String get inboxImIn;

  /// No description provided for @inboxVetoed.
  ///
  /// In en, this message translates to:
  /// **'Vetoed. Only you two will ever know.'**
  String get inboxVetoed;

  /// No description provided for @inboxApproved.
  ///
  /// In en, this message translates to:
  /// **'You\'re in! If they like you back, it\'s a double.'**
  String get inboxApproved;

  /// No description provided for @inboxWaitingOnFriend.
  ///
  /// In en, this message translates to:
  /// **'WAITING ON YOUR FRIEND'**
  String get inboxWaitingOnFriend;

  /// No description provided for @inboxYouLiked.
  ///
  /// In en, this message translates to:
  /// **'You liked {duo} as {myDuo}. {friend} has {hours}h to veto.'**
  String inboxYouLiked(String duo, String myDuo, String friend, int hours);

  /// No description provided for @inboxWaitingOnThem.
  ///
  /// In en, this message translates to:
  /// **'WAITING ON THEM'**
  String get inboxWaitingOnThem;

  /// No description provided for @inboxLikedAs.
  ///
  /// In en, this message translates to:
  /// **'{duo}, liked as {myDuo}'**
  String inboxLikedAs(String duo, String myDuo);

  /// No description provided for @inboxMatches.
  ///
  /// In en, this message translates to:
  /// **'MATCHES'**
  String get inboxMatches;

  /// No description provided for @inboxMatchedAs.
  ///
  /// In en, this message translates to:
  /// **'It\'s a double with {myDuo}'**
  String inboxMatchedAs(String myDuo);

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When you or your friend like a duo, it shows up here so you can decide together.'**
  String get inboxEmptyBody;

  /// No description provided for @matchOverline.
  ///
  /// In en, this message translates to:
  /// **'X O X O'**
  String get matchOverline;

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s a double!'**
  String get matchTitle;

  /// No description provided for @matchBody.
  ///
  /// In en, this message translates to:
  /// **'All four of you said yes.'**
  String get matchBody;

  /// No description provided for @matchColorsMixed.
  ///
  /// In en, this message translates to:
  /// **'YOUR DUO COLORS JUST MIXED'**
  String get matchColorsMixed;

  /// No description provided for @matchSameColor.
  ///
  /// In en, this message translates to:
  /// **'YOU BOTH PICKED THIS COLOR'**
  String get matchSameColor;

  /// No description provided for @matchNewColor.
  ///
  /// In en, this message translates to:
  /// **'New color unlocked'**
  String get matchNewColor;

  /// No description provided for @matchKeepSwiping.
  ///
  /// In en, this message translates to:
  /// **'Keep swiping'**
  String get matchKeepSwiping;

  /// No description provided for @matchBackToInbox.
  ///
  /// In en, this message translates to:
  /// **'Back to inbox'**
  String get matchBackToInbox;

  /// No description provided for @matchNotFound.
  ///
  /// In en, this message translates to:
  /// **'This match isn\'t available anymore.'**
  String get matchNotFound;

  /// Screen reader summary of the match cards.
  ///
  /// In en, this message translates to:
  /// **'{mine} matched with {theirs}'**
  String matchLabel(String mine, String theirs);

  /// No description provided for @errorChatGone.
  ///
  /// In en, this message translates to:
  /// **'This chat isn\'t available anymore.'**
  String get errorChatGone;

  /// No description provided for @errorMessageLength.
  ///
  /// In en, this message translates to:
  /// **'Messages can be 1 to 2,000 characters.'**
  String get errorMessageLength;

  /// No description provided for @errorChatSlowDown.
  ///
  /// In en, this message translates to:
  /// **'That\'s a lot of messages at once. Try again in a minute.'**
  String get errorChatSlowDown;

  /// No description provided for @matchOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Open your group chat'**
  String get matchOpenChat;

  /// The four people in a group chat, under its title.
  ///
  /// In en, this message translates to:
  /// **'{a}, {b}, {c} & {d}'**
  String chatFourNames(String a, String b, String c, String d);

  /// After two color dots (my duo's + their duo's).
  ///
  /// In en, this message translates to:
  /// **'= your chat color, {mix}'**
  String chatColorPill(String mix);

  /// Screen reader text for the color pill.
  ///
  /// In en, this message translates to:
  /// **'Your chat color is {mix}'**
  String chatColorPillLabel(String mix);

  /// No description provided for @chatIcebreaker.
  ///
  /// In en, this message translates to:
  /// **'ICEBREAKER'**
  String get chatIcebreaker;

  /// No description provided for @chatIcebreaker1.
  ///
  /// In en, this message translates to:
  /// **'What\'s the best date you\'ve ever been on?'**
  String get chatIcebreaker1;

  /// No description provided for @chatIcebreaker2.
  ///
  /// In en, this message translates to:
  /// **'Trivia, karaoke or mini golf?'**
  String get chatIcebreaker2;

  /// No description provided for @chatIcebreaker3.
  ///
  /// In en, this message translates to:
  /// **'What does a perfect Saturday night look like?'**
  String get chatIcebreaker3;

  /// No description provided for @chatIcebreaker4.
  ///
  /// In en, this message translates to:
  /// **'Which of you two is the better dancer?'**
  String get chatIcebreaker4;

  /// No description provided for @chatIcebreaker5.
  ///
  /// In en, this message translates to:
  /// **'What\'s your go-to order at a taco truck?'**
  String get chatIcebreaker5;

  /// No description provided for @chatIcebreaker6.
  ///
  /// In en, this message translates to:
  /// **'What\'s the most fun thing you\'ve done in town lately?'**
  String get chatIcebreaker6;

  /// No description provided for @chatMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatMessageHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Screen reader text for one message.
  ///
  /// In en, this message translates to:
  /// **'{name}: {body}'**
  String chatBubbleLabel(String name, String body);

  /// The newest message under a chat row in the Inbox.
  ///
  /// In en, this message translates to:
  /// **'{name}: {body}'**
  String inboxChatPreview(String name, String body);

  /// No description provided for @inboxChatNew.
  ///
  /// In en, this message translates to:
  /// **'New match. Say hi!'**
  String get inboxChatNew;

  /// Screen reader text for the unread dot on a chat row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread message} other{{count} unread messages}}'**
  String inboxUnread(int count);

  /// Sender name for a message whose sender deleted their account.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get chatDeletedUser;

  /// No description provided for @chatLoadOlderFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load older messages. Scroll up to try again.'**
  String get chatLoadOlderFailed;

  /// Screen reader label for the ellipsis menu buttons.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// D12 sheet title for a duo.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String reportTitle(String name);

  /// D12 sheet title when reporting a message.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get reportMessageTitle;

  /// The reported message, quoted under the title.
  ///
  /// In en, this message translates to:
  /// **'From {name}: \"{body}\"'**
  String reportMessageFrom(String name, String body);

  /// No description provided for @reportBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t know you reported them. Our team reviews every report within 24 hours.'**
  String get reportBody;

  /// Screen reader label for the reason list.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting?'**
  String get reportReasonsLabel;

  /// No description provided for @reportReasonUnderage.
  ///
  /// In en, this message translates to:
  /// **'Seems under 18'**
  String get reportReasonUnderage;

  /// No description provided for @reportReasonFakeProfile.
  ///
  /// In en, this message translates to:
  /// **'Fake profile'**
  String get reportReasonFakeProfile;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety concern'**
  String get reportReasonSafety;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else we should know? (optional)'**
  String get reportDetailsHint;

  /// No description provided for @reportBlockDuo.
  ///
  /// In en, this message translates to:
  /// **'Also block this duo'**
  String get reportBlockDuo;

  /// Block toggle when reporting a message.
  ///
  /// In en, this message translates to:
  /// **'Also block {name}'**
  String reportBlockPerson(String name);

  /// No description provided for @reportBlockHint.
  ///
  /// In en, this message translates to:
  /// **'Hides you from each other everywhere'**
  String get reportBlockHint;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reportCancel;

  /// No description provided for @reportSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Thanks for telling us'**
  String get reportSentTitle;

  /// No description provided for @reportSentBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll review it within 24 hours. If you\'re ever in danger, contact local emergency services.'**
  String get reportSentBody;

  /// No description provided for @reportSentBlocked.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked them, so you won\'t see each other again. We\'ll review your report within 24 hours.'**
  String get reportSentBlocked;

  /// No description provided for @reportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reportDone;

  /// No description provided for @chatMenuReport.
  ///
  /// In en, this message translates to:
  /// **'Report or block'**
  String get chatMenuReport;

  /// No description provided for @chatMenuUnmatch.
  ///
  /// In en, this message translates to:
  /// **'Unmatch'**
  String get chatMenuUnmatch;

  /// Confirmation before unmatching.
  ///
  /// In en, this message translates to:
  /// **'Unmatch {name}?'**
  String unmatchTitle(String name);

  /// No description provided for @unmatchBody.
  ///
  /// In en, this message translates to:
  /// **'The chat closes for all four of you. Your chat color stays unlocked.'**
  String get unmatchBody;

  /// No description provided for @unmatchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unmatch'**
  String get unmatchConfirm;

  /// Screen reader hint for long-pressing a chat bubble.
  ///
  /// In en, this message translates to:
  /// **'Report message'**
  String get messageReportHint;

  /// No description provided for @leaveDuoMenu.
  ///
  /// In en, this message translates to:
  /// **'Leave duo'**
  String get leaveDuoMenu;

  /// Confirmation before leaving a duo; name is the friend's first name.
  ///
  /// In en, this message translates to:
  /// **'Leave your duo with {name}?'**
  String leaveDuoTitle(String name);

  /// No description provided for @leaveDuoBody.
  ///
  /// In en, this message translates to:
  /// **'This ends the duo for both of you, along with its matches and likes. Your colors stay unlocked.'**
  String get leaveDuoBody;

  /// No description provided for @leaveDuoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave duo'**
  String get leaveDuoConfirm;

  /// Cancel button on unmatch and leave-duo confirmations.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @errorSafetyGone.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that anymore. It may have already been removed.'**
  String get errorSafetyGone;

  /// No description provided for @errorReportInvalid.
  ///
  /// In en, this message translates to:
  /// **'That report didn\'t go through. Pick a reason and keep details under 1,000 characters.'**
  String get errorReportInvalid;

  /// No description provided for @errorReportLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent a lot of reports today. Try again tomorrow. If you\'re in danger, contact local emergency services.'**
  String get errorReportLimit;

  /// No description provided for @meAccountHeader.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get meAccountHeader;

  /// No description provided for @meDownloadData.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get meDownloadData;

  /// No description provided for @meDownloadDataHint.
  ///
  /// In en, this message translates to:
  /// **'A copy of everything we store about you'**
  String get meDownloadDataHint;

  /// No description provided for @meDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get meDeleteAccount;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'Your data is ready to save or send.'**
  String get exportReady;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. Here\'s what happens:'**
  String get deleteBody;

  /// No description provided for @deletePointProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile, messages and colors are erased.'**
  String get deletePointProfile;

  /// No description provided for @deletePointDuos.
  ///
  /// In en, this message translates to:
  /// **'Your duos end, along with their matches and likes.'**
  String get deletePointDuos;

  /// No description provided for @deletePointFriends.
  ///
  /// In en, this message translates to:
  /// **'Your friends keep the colors you unlocked together.'**
  String get deletePointFriends;

  /// No description provided for @deletePointTiming.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out right away, and everything is gone within 30 days.'**
  String get deletePointTiming;

  /// No description provided for @deleteWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you leaving?'**
  String get deleteWhyTitle;

  /// No description provided for @deleteWhyBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. We save your answer without your name or account.'**
  String get deleteWhyBody;

  /// No description provided for @deleteReasonMetSomeone.
  ///
  /// In en, this message translates to:
  /// **'I met someone'**
  String get deleteReasonMetSomeone;

  /// No description provided for @deleteReasonFewDuos.
  ///
  /// In en, this message translates to:
  /// **'Not enough duos near me'**
  String get deleteReasonFewDuos;

  /// No description provided for @deleteReasonMatches.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t like my matches'**
  String get deleteReasonMatches;

  /// No description provided for @deleteReasonNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Something wasn\'t working'**
  String get deleteReasonNotWorking;

  /// No description provided for @deleteReasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy or safety'**
  String get deleteReasonPrivacy;

  /// No description provided for @deleteReasonBreak.
  ///
  /// In en, this message translates to:
  /// **'Taking a break'**
  String get deleteReasonBreak;

  /// No description provided for @deleteReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get deleteReasonOther;

  /// No description provided for @deleteCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything you\'d like to tell us?'**
  String get deleteCommentLabel;

  /// No description provided for @deleteWord.
  ///
  /// In en, this message translates to:
  /// **'delete'**
  String get deleteWord;

  /// No description provided for @deleteTypeWord.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String deleteTypeWord(String word);

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteConfirm;

  /// No description provided for @deleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get deleteKeep;

  /// No description provided for @errorExportLimit.
  ///
  /// In en, this message translates to:
  /// **'You can download your data 3 times a day. Try again tomorrow.'**
  String get errorExportLimit;

  /// No description provided for @photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Your photos'**
  String get photosTitle;

  /// No description provided for @photosMain.
  ///
  /// In en, this message translates to:
  /// **'Main photo'**
  String get photosMain;

  /// No description provided for @photosNumber.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photosNumber(int number);

  /// No description provided for @photosAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get photosAdd;

  /// No description provided for @photosFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from your photos'**
  String get photosFromLibrary;

  /// No description provided for @photosTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photosTakePhoto;

  /// No description provided for @photosMakeMain.
  ///
  /// In en, this message translates to:
  /// **'Make main photo'**
  String get photosMakeMain;

  /// No description provided for @photosRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photosRemove;

  /// No description provided for @photosUploading.
  ///
  /// In en, this message translates to:
  /// **'Adding your photo'**
  String get photosUploading;

  /// No description provided for @photosRejected.
  ///
  /// In en, this message translates to:
  /// **'Hidden: not approved'**
  String get photosRejected;

  /// No description provided for @photosEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add at least one photo of you. Your duos show up in Discover once you and your friend both have one.'**
  String get photosEmptyHint;

  /// No description provided for @photosMainHint.
  ///
  /// In en, this message translates to:
  /// **'Your main photo is the one shown first.'**
  String get photosMainHint;

  /// No description provided for @photosRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get photosRetry;

  /// No description provided for @errorPhotoTooMany.
  ///
  /// In en, this message translates to:
  /// **'You already have 6 photos. Remove one to add another.'**
  String get errorPhotoTooMany;

  /// No description provided for @errorPhotoLimit.
  ///
  /// In en, this message translates to:
  /// **'That\'s a lot of photos for one day. Try again tomorrow.'**
  String get errorPhotoLimit;

  /// No description provided for @errorPhotoInvalid.
  ///
  /// In en, this message translates to:
  /// **'That photo didn\'t work. Try a different one.'**
  String get errorPhotoInvalid;

  /// No description provided for @errorPhotoGone.
  ///
  /// In en, this message translates to:
  /// **'That photo is already gone.'**
  String get errorPhotoGone;

  /// No description provided for @errorPhotoAccess.
  ///
  /// In en, this message translates to:
  /// **'Double Dat can\'t open your photos. You can allow it in Settings.'**
  String get errorPhotoAccess;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsOpen.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsOpen;

  /// No description provided for @notificationsOpenUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, new'**
  String get notificationsOpenUnread;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get notificationsUnread;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing new yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Likes to review, vetoes and matches show up here.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationLikeToVeto.
  ///
  /// In en, this message translates to:
  /// **'{friend} liked {duo}. Veto?'**
  String notificationLikeToVeto(String friend, String duo);

  /// No description provided for @notificationLikeVetoed.
  ///
  /// In en, this message translates to:
  /// **'{friend} vetoed your like for {duo}.'**
  String notificationLikeVetoed(String friend, String duo);

  /// No description provided for @notificationMatch.
  ///
  /// In en, this message translates to:
  /// **'It\'s a double! You two matched with {duo}.'**
  String notificationMatch(String duo);

  /// No description provided for @notificationMatchNewColor.
  ///
  /// In en, this message translates to:
  /// **'It\'s a double! You two matched with {duo}, and unlocked a new color.'**
  String notificationMatchNewColor(String duo);

  /// No description provided for @notificationMessage.
  ///
  /// In en, this message translates to:
  /// **'New messages in your chat with {duo}'**
  String notificationMessage(String duo);

  /// No description provided for @notificationJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get notificationJustNow;

  /// No description provided for @notificationMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String notificationMinutesAgo(int minutes);

  /// No description provided for @notificationHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String notificationHoursAgo(int hours);

  /// No description provided for @notificationYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationYesterday;

  /// No description provided for @notificationDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String notificationDaysAgo(int days);

  /// No description provided for @notificationDate.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String notificationDate(DateTime date);

  /// No description provided for @errorLocationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Share your location to see duos nearby.'**
  String get errorLocationNeeded;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find your location. Try again in a moment.'**
  String get errorLocationUnavailable;

  /// No description provided for @errorLocationTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Your location changed a moment ago. Try again in about 15 minutes.'**
  String get errorLocationTooSoon;

  /// No description provided for @locationShareTitle.
  ///
  /// In en, this message translates to:
  /// **'See duos near you'**
  String get locationShareTitle;

  /// No description provided for @locationShareBody.
  ///
  /// In en, this message translates to:
  /// **'Share your approximate location and we\'ll show you duos nearby. Other people only ever see a rough distance, like 2 mi.'**
  String get locationShareBody;

  /// No description provided for @locationShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get locationShareButton;

  /// No description provided for @locationBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Double Dat'**
  String get locationBlockedTitle;

  /// No description provided for @locationBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'To see duos nearby, allow location for Double Dat in your phone\'s settings.'**
  String get locationBlockedBody;

  /// No description provided for @locationServicesOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Location is off on your phone'**
  String get locationServicesOffTitle;

  /// No description provided for @locationServicesOffBody.
  ///
  /// In en, this message translates to:
  /// **'To see duos nearby, turn on location in your phone\'s settings.'**
  String get locationServicesOffBody;

  /// No description provided for @locationOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locationOpenSettings;

  /// No description provided for @discoverEmptyWiden.
  ///
  /// In en, this message translates to:
  /// **'Try widening your distance, or check back soon.'**
  String get discoverEmptyWiden;

  /// No description provided for @discoverChangeDistance.
  ///
  /// In en, this message translates to:
  /// **'Change distance'**
  String get discoverChangeDistance;

  /// No description provided for @meDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get meDistance;

  /// No description provided for @meDiscoveryRetry.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this. Tap to try again.'**
  String get meDiscoveryRetry;

  /// No description provided for @meStopLocation.
  ///
  /// In en, this message translates to:
  /// **'Stop using my location'**
  String get meStopLocation;

  /// No description provided for @meStopLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Deletes the location we have for you'**
  String get meStopLocationHint;

  /// No description provided for @distanceTitle.
  ///
  /// In en, this message translates to:
  /// **'How far should we look?'**
  String get distanceTitle;

  /// No description provided for @distanceUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {miles} miles'**
  String distanceUpTo(int miles);

  /// No description provided for @stopLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop using your location?'**
  String get stopLocationTitle;

  /// No description provided for @stopLocationBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll delete it, and you won\'t see duos in Discover until you share it again. You may need to wait 15 minutes to do that.'**
  String get stopLocationBody;

  /// No description provided for @stopLocationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop using it'**
  String get stopLocationConfirm;

  /// No description provided for @stopLocationDone.
  ///
  /// In en, this message translates to:
  /// **'Your location is deleted.'**
  String get stopLocationDone;

  /// No description provided for @signInPrivacy.
  ///
  /// In en, this message translates to:
  /// **'We never share your email, and your friend and matches can\'t see it.'**
  String get signInPrivacy;

  /// No description provided for @signInEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@email.com'**
  String get signInEmailHint;

  /// No description provided for @signInCodePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Never share this code. Double Dat will never ask you for it.'**
  String get signInCodePrivacy;

  /// No description provided for @signInCodeExpiry.
  ///
  /// In en, this message translates to:
  /// **'Codes expire after 10 minutes. Check your spam folder too.'**
  String get signInCodeExpiry;

  /// No description provided for @signInCodeOnce.
  ///
  /// In en, this message translates to:
  /// **'Each code only works once.'**
  String get signInCodeOnce;

  /// No description provided for @signInResendIn.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get a code? Resend in {time}'**
  String signInResendIn(String time);

  /// No description provided for @errorGender.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one of Woman, Man or Nonbinary, so we know who to show you to.'**
  String get errorGender;

  /// No description provided for @errorHeight.
  ///
  /// In en, this message translates to:
  /// **'Pick your height.'**
  String get errorHeight;

  /// No description provided for @errorCity.
  ///
  /// In en, this message translates to:
  /// **'Add your city.'**
  String get errorCity;

  /// No description provided for @errorSetupPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2 photos.'**
  String get errorSetupPhotos;

  /// No description provided for @errorInterests.
  ///
  /// In en, this message translates to:
  /// **'Pick up to 5 interests.'**
  String get errorInterests;

  /// No description provided for @errorPrompts.
  ///
  /// In en, this message translates to:
  /// **'Answer at least 1 prompt.'**
  String get errorPrompts;

  /// No description provided for @errorMeet.
  ///
  /// In en, this message translates to:
  /// **'Pick who you\'d like to meet.'**
  String get errorMeet;

  /// No description provided for @errorLookingFor.
  ///
  /// In en, this message translates to:
  /// **'Pick what you\'re looking for.'**
  String get errorLookingFor;

  /// No description provided for @errorLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Double Dat can\'t see your location. Type your city instead, or turn location on in Settings.'**
  String get errorLocationDenied;

  /// No description provided for @errorCityNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that city. Check the spelling and your connection, then try again.'**
  String get errorCityNotFound;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @setupProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {total}'**
  String setupProgress(int number, int total);

  /// No description provided for @setupLookingForTag.
  ///
  /// In en, this message translates to:
  /// **'What you\'re looking for'**
  String get setupLookingForTag;

  /// No description provided for @setupUseAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get setupUseAnotherAccount;

  /// No description provided for @setupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get setupContinue;

  /// No description provided for @setupFinishProfile.
  ///
  /// In en, this message translates to:
  /// **'Finish profile'**
  String get setupFinishProfile;

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setupDone;

  /// No description provided for @setupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get setupSkip;

  /// No description provided for @setupChangeLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Edit profile.'**
  String get setupChangeLater;

  /// No description provided for @setupAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get setupAboutTitle;

  /// No description provided for @setupAboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is how you\'ll show up to other duos.'**
  String get setupAboutSubtitle;

  /// No description provided for @setupAboutNote.
  ///
  /// In en, this message translates to:
  /// **'Only your age shows on your profile, never your birthday. You must be 18 or older.'**
  String get setupAboutNote;

  /// No description provided for @setupAboutBirthdayFixed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change your birthday later, so double-check it.'**
  String get setupAboutBirthdayFixed;

  /// No description provided for @birthdayMonth.
  ///
  /// In en, this message translates to:
  /// **'Birth month'**
  String get birthdayMonth;

  /// No description provided for @birthdayDay.
  ///
  /// In en, this message translates to:
  /// **'Birth day'**
  String get birthdayDay;

  /// No description provided for @birthdayYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthdayYear;

  /// No description provided for @birthdayMonthHint.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get birthdayMonthHint;

  /// No description provided for @birthdayDayHint.
  ///
  /// In en, this message translates to:
  /// **'DD'**
  String get birthdayDayHint;

  /// No description provided for @birthdayYearHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get birthdayYearHint;

  /// No description provided for @ageConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re {age}?'**
  String ageConfirmTitle(int age);

  /// No description provided for @ageConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Born {date}. You can\'t change this later.'**
  String ageConfirmBody(String date);

  /// No description provided for @ageConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, that\'s me'**
  String get ageConfirmYes;

  /// No description provided for @ageConfirmFix.
  ///
  /// In en, this message translates to:
  /// **'Fix my birthday'**
  String get ageConfirmFix;

  /// No description provided for @setupGenderTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you identify?'**
  String get setupGenderTitle;

  /// No description provided for @setupGenderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick what fits you best.'**
  String get setupGenderSubtitle;

  /// No description provided for @genderMore.
  ///
  /// In en, this message translates to:
  /// **'Add your own words'**
  String get genderMore;

  /// No description provided for @genderShow.
  ///
  /// In en, this message translates to:
  /// **'Show my gender on my profile'**
  String get genderShow;

  /// No description provided for @setupHeightTitle.
  ///
  /// In en, this message translates to:
  /// **'How tall are you?'**
  String get setupHeightTitle;

  /// No description provided for @setupHeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Slide the ruler to your height.'**
  String get setupHeightSubtitle;

  /// No description provided for @setupHeightNote.
  ///
  /// In en, this message translates to:
  /// **'Your height shows on your profile. You can change it later.'**
  String get setupHeightNote;

  /// No description provided for @heightMarks.
  ///
  /// In en, this message translates to:
  /// **'{feet}′ {inches}″'**
  String heightMarks(int feet, int inches);

  /// No description provided for @heightWords.
  ///
  /// In en, this message translates to:
  /// **'{feet} ft {inches} in'**
  String heightWords(int feet, int inches);

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'{cm} cm'**
  String heightCm(int cm);

  /// No description provided for @heightNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get heightNotSet;

  /// No description provided for @heightUnitFeet.
  ///
  /// In en, this message translates to:
  /// **'ft / in'**
  String get heightUnitFeet;

  /// No description provided for @heightUnitCm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get heightUnitCm;

  /// No description provided for @heightUseFeet.
  ///
  /// In en, this message translates to:
  /// **'Use feet and inches'**
  String get heightUseFeet;

  /// No description provided for @heightUseCentimeters.
  ///
  /// In en, this message translates to:
  /// **'Use centimeters'**
  String get heightUseCentimeters;

  /// No description provided for @setupLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you live?'**
  String get setupLocationTitle;

  /// No description provided for @setupLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show you duos nearby.'**
  String get setupLocationSubtitle;

  /// No description provided for @setupLocationNote.
  ///
  /// In en, this message translates to:
  /// **'Only your city shows on your profile, never your exact location.'**
  String get setupLocationNote;

  /// No description provided for @cityUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get cityUseLocation;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your city'**
  String get cityHint;

  /// No description provided for @setupPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your photos'**
  String get setupPhotosTitle;

  /// No description provided for @setupPhotosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add at least 2. Group pics are fine, just make sure one shows only you.'**
  String get setupPhotosSubtitle;

  /// No description provided for @setupPhotosTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: a pic with your duo bestie is a great way to show your vibe.'**
  String get setupPhotosTip;

  /// No description provided for @setupPhotosDrag.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag photos to reorder. Your first photo is your main one.'**
  String get setupPhotosDrag;

  /// No description provided for @setupPhotosMainTag.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get setupPhotosMainTag;

  /// No description provided for @setupLifestyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your lifestyle'**
  String get setupLifestyleTitle;

  /// No description provided for @setupLifestyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All optional. Pick what you want to share.'**
  String get setupLifestyleSubtitle;

  /// No description provided for @setupLifestyleNote.
  ///
  /// In en, this message translates to:
  /// **'Anything you skip stays off your profile.'**
  String get setupLifestyleNote;

  /// No description provided for @lifestyleDrinking.
  ///
  /// In en, this message translates to:
  /// **'Drinking'**
  String get lifestyleDrinking;

  /// No description provided for @lifestyleSmoking.
  ///
  /// In en, this message translates to:
  /// **'Smoking'**
  String get lifestyleSmoking;

  /// No description provided for @lifestyleCannabis.
  ///
  /// In en, this message translates to:
  /// **'Cannabis'**
  String get lifestyleCannabis;

  /// No description provided for @lifestyleExercise.
  ///
  /// In en, this message translates to:
  /// **'Working out'**
  String get lifestyleExercise;

  /// No description provided for @lifestyleKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get lifestyleKids;

  /// No description provided for @lifestyleYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get lifestyleYes;

  /// No description provided for @lifestyleSocially.
  ///
  /// In en, this message translates to:
  /// **'Socially'**
  String get lifestyleSocially;

  /// No description provided for @lifestyleNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get lifestyleNo;

  /// No description provided for @lifestyleSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get lifestyleSometimes;

  /// No description provided for @lifestyleOften.
  ///
  /// In en, this message translates to:
  /// **'Often'**
  String get lifestyleOften;

  /// No description provided for @lifestyleRarely.
  ///
  /// In en, this message translates to:
  /// **'Rarely'**
  String get lifestyleRarely;

  /// No description provided for @lifestyleHaveKids.
  ///
  /// In en, this message translates to:
  /// **'Have kids'**
  String get lifestyleHaveKids;

  /// No description provided for @lifestyleWantKids.
  ///
  /// In en, this message translates to:
  /// **'Want someday'**
  String get lifestyleWantKids;

  /// No description provided for @lifestyleNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get lifestyleNotSure;

  /// No description provided for @setupInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you into?'**
  String get setupInterestsTitle;

  /// No description provided for @setupInterestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up to 5. We use these to suggest double dates.'**
  String get setupInterestsSubtitle;

  /// No description provided for @interestsPicked.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} picked'**
  String interestsPicked(int count, int max);

  /// No description provided for @interestBrunch.
  ///
  /// In en, this message translates to:
  /// **'Brunch'**
  String get interestBrunch;

  /// No description provided for @interestTrivia.
  ///
  /// In en, this message translates to:
  /// **'Trivia night'**
  String get interestTrivia;

  /// No description provided for @interestKaraoke.
  ///
  /// In en, this message translates to:
  /// **'Karaoke'**
  String get interestKaraoke;

  /// No description provided for @interestHiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get interestHiking;

  /// No description provided for @interestConcerts.
  ///
  /// In en, this message translates to:
  /// **'Concerts'**
  String get interestConcerts;

  /// No description provided for @interestWineBars.
  ///
  /// In en, this message translates to:
  /// **'Wine bars'**
  String get interestWineBars;

  /// No description provided for @interestBowling.
  ///
  /// In en, this message translates to:
  /// **'Bowling'**
  String get interestBowling;

  /// No description provided for @interestMiniGolf.
  ///
  /// In en, this message translates to:
  /// **'Mini golf'**
  String get interestMiniGolf;

  /// No description provided for @interestCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking'**
  String get interestCooking;

  /// No description provided for @interestGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get interestGaming;

  /// No description provided for @interestDancing.
  ///
  /// In en, this message translates to:
  /// **'Dancing'**
  String get interestDancing;

  /// No description provided for @interestCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get interestCoffee;

  /// No description provided for @interestBeach.
  ///
  /// In en, this message translates to:
  /// **'Beach days'**
  String get interestBeach;

  /// No description provided for @interestComedy.
  ///
  /// In en, this message translates to:
  /// **'Comedy shows'**
  String get interestComedy;

  /// No description provided for @interestRoadTrips.
  ///
  /// In en, this message translates to:
  /// **'Road trips'**
  String get interestRoadTrips;

  /// No description provided for @interestThrifting.
  ///
  /// In en, this message translates to:
  /// **'Thrifting'**
  String get interestThrifting;

  /// No description provided for @interestYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get interestYoga;

  /// No description provided for @interestSports.
  ///
  /// In en, this message translates to:
  /// **'Sports games'**
  String get interestSports;

  /// No description provided for @setupPromptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Show some personality'**
  String get setupPromptsTitle;

  /// No description provided for @setupPromptsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answer up to 3 prompts so other duos get a feel for you.'**
  String get setupPromptsSubtitle;

  /// No description provided for @setupPromptsNote.
  ///
  /// In en, this message translates to:
  /// **'Add at least 1 prompt to finish your profile.'**
  String get setupPromptsNote;

  /// No description provided for @promptPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a prompt'**
  String get promptPick;

  /// No description provided for @promptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get promptEdit;

  /// No description provided for @promptHint.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get promptHint;

  /// No description provided for @promptDone.
  ///
  /// In en, this message translates to:
  /// **'Save answer'**
  String get promptDone;

  /// No description provided for @promptRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this prompt'**
  String get promptRemove;

  /// No description provided for @promptLength.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String promptLength(int count, int max);

  /// No description provided for @promptIdealDoubleDate.
  ///
  /// In en, this message translates to:
  /// **'Our ideal double date is…'**
  String get promptIdealDoubleDate;

  /// No description provided for @promptFriendDescribesMe.
  ///
  /// In en, this message translates to:
  /// **'My best friend would describe me as…'**
  String get promptFriendDescribesMe;

  /// No description provided for @promptDuoKnownFor.
  ///
  /// In en, this message translates to:
  /// **'My duo is known for…'**
  String get promptDuoKnownFor;

  /// No description provided for @promptGoToKaraoke.
  ///
  /// In en, this message translates to:
  /// **'My go-to karaoke song is…'**
  String get promptGoToKaraoke;

  /// No description provided for @promptNeverSayNo.
  ///
  /// In en, this message translates to:
  /// **'I\'ll never say no to…'**
  String get promptNeverSayNo;

  /// No description provided for @promptBestStory.
  ///
  /// In en, this message translates to:
  /// **'Ask me about the time I…'**
  String get promptBestStory;

  /// No description provided for @promptPerfectSunday.
  ///
  /// In en, this message translates to:
  /// **'My perfect Sunday looks like…'**
  String get promptPerfectSunday;

  /// No description provided for @promptHiddenTalent.
  ///
  /// In en, this message translates to:
  /// **'My hidden talent is…'**
  String get promptHiddenTalent;

  /// No description provided for @promptWinMeOver.
  ///
  /// In en, this message translates to:
  /// **'The way to win me over is…'**
  String get promptWinMeOver;

  /// No description provided for @promptDebateTopic.
  ///
  /// In en, this message translates to:
  /// **'I\'ll happily debate anyone about…'**
  String get promptDebateTopic;

  /// No description provided for @setupMeetTitle.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to meet?'**
  String get setupMeetTitle;

  /// No description provided for @setupMeetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick everyone you\'re open to dating. Your duo picks for themselves.'**
  String get setupMeetSubtitle;

  /// No description provided for @setupMeetNote.
  ///
  /// In en, this message translates to:
  /// **'This is never shown on your profile.'**
  String get setupMeetNote;

  /// No description provided for @setupRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your range'**
  String get setupRangeTitle;

  /// No description provided for @setupRangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who should show up in your matches?'**
  String get setupRangeSubtitle;

  /// No description provided for @setupRangeNote.
  ///
  /// In en, this message translates to:
  /// **'Your duo\'s settings are combined with yours when you match.'**
  String get setupRangeNote;

  /// No description provided for @rangeDistance.
  ///
  /// In en, this message translates to:
  /// **'Max distance'**
  String get rangeDistance;

  /// No description provided for @rangeMiles.
  ///
  /// In en, this message translates to:
  /// **'{miles} miles'**
  String rangeMiles(int miles);

  /// No description provided for @rangeLookFarther.
  ///
  /// In en, this message translates to:
  /// **'Show duos a little farther away if I run out'**
  String get rangeLookFarther;

  /// No description provided for @setupGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get setupGoalTitle;

  /// No description provided for @setupGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Be honest. It helps us match you with duos on the same page.'**
  String get setupGoalSubtitle;

  /// No description provided for @goalSerious.
  ///
  /// In en, this message translates to:
  /// **'Something serious'**
  String get goalSerious;

  /// No description provided for @goalSeriousDetail.
  ///
  /// In en, this message translates to:
  /// **'A long-term relationship'**
  String get goalSeriousDetail;

  /// No description provided for @goalFun.
  ///
  /// In en, this message translates to:
  /// **'Something fun'**
  String get goalFun;

  /// No description provided for @goalFunDetail.
  ///
  /// In en, this message translates to:
  /// **'Dates, no pressure'**
  String get goalFunDetail;

  /// No description provided for @goalFriends.
  ///
  /// In en, this message translates to:
  /// **'New friends'**
  String get goalFriends;

  /// No description provided for @goalFriendsDetail.
  ///
  /// In en, this message translates to:
  /// **'More people to hang with'**
  String get goalFriendsDetail;

  /// No description provided for @goalUnsure.
  ///
  /// In en, this message translates to:
  /// **'Still figuring it out'**
  String get goalUnsure;

  /// No description provided for @goalUnsureDetail.
  ///
  /// In en, this message translates to:
  /// **'Open to seeing what happens'**
  String get goalUnsureDetail;

  /// No description provided for @editHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get editHeight;

  /// No description provided for @editPrompts.
  ///
  /// In en, this message translates to:
  /// **'Your prompts'**
  String get editPrompts;

  /// No description provided for @rangeAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String rangeAge(int age);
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
