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

  @override
  String get welcomeInvited => 'A friend invited me';

  @override
  String get tabDuos => 'Duos';

  @override
  String get tabMe => 'Me';

  @override
  String get duosTitle => 'Your duos';

  @override
  String duosCount(int count) {
    return '$count of 3';
  }

  @override
  String get duosEmptyTitle => 'Make your first duo';

  @override
  String get duosEmptyBody =>
      'Pick a friend to go on double dates with. Each duo gets its own color, and making one unlocks it for your whole app.';

  @override
  String get duosMakeDuo => 'Make a duo';

  @override
  String get duosHaveCode => 'Have a code? Join a friend\'s duo';

  @override
  String duosPairName(String name) {
    return 'You & $name';
  }

  @override
  String get duosYourFriend => 'your friend';

  @override
  String get duosBackgroundBadge => 'Background';

  @override
  String get duosGroupHangTag => 'Group hang';

  @override
  String duosPendingNeedsYou(String name) {
    return '$name joined. Name your duo and pick its color.';
  }

  @override
  String duosPendingWaiting(String name) {
    return 'Waiting for $name to name your duo and pick its color.';
  }

  @override
  String get duosSetUp => 'Set up duo';

  @override
  String get duosMoreSlotTitle => 'Make another duo';

  @override
  String get duosMoreSlotBody => 'Invite a friend to unlock one more color.';

  @override
  String get makeDuoTitle => 'Make a duo';

  @override
  String get makeDuoInviteTitle => 'Invite a friend';

  @override
  String get makeDuoInviteBody =>
      'Get a code and send it to your friend. When they join with it, you\'ll name your duo and pick its color.';

  @override
  String get makeDuoGetCode => 'Get an invite code';

  @override
  String get makeDuoCodeLabel => 'Your invite code';

  @override
  String get makeDuoCopy => 'Copy code';

  @override
  String get makeDuoCopied => 'Code copied';

  @override
  String makeDuoExpires(String date) {
    return 'Works once. Expires $date.';
  }

  @override
  String get makeDuoWaiting => 'Waiting for your friend to join';

  @override
  String get makeDuoCheckAgain => 'Check again';

  @override
  String get makeDuoNotYet => 'Not yet. We\'ll check again when you come back to the app.';

  @override
  String get makeDuoExpired => 'This code expired.';

  @override
  String get makeDuoNewCode => 'Get a new code';

  @override
  String get makeDuoLimitTitle => 'You have 3 duos';

  @override
  String get makeDuoLimitBody => 'That\'s the most you can have. Leave one to make room for a new friend.';

  @override
  String get makeDuoFriendJoined => 'Joined';

  @override
  String get makeDuoNameLabel => 'Duo name';

  @override
  String get makeDuoNameHint => 'Optional, like The Taco Twins';

  @override
  String get makeDuoColorLabel => 'Pick your duo color';

  @override
  String get makeDuoColorHelp =>
      'This becomes your duo page\'s color and unlocks it as a background for your whole app.';

  @override
  String makeDuoColorInUse(String color) {
    return '$color, already used by another of your duos';
  }

  @override
  String makeDuoPreview(String name) {
    return '$name · preview';
  }

  @override
  String makeDuoCreate(String color) {
    return 'Create duo + unlock $color';
  }

  @override
  String get makeDuoPickColor => 'Pick a color first';

  @override
  String get joinTitle => 'Join a duo';

  @override
  String get joinBody => 'Enter the code your friend sent you.';

  @override
  String get joinCodeLabel => 'Invite code';

  @override
  String get joinCodeHint => '10 letters and numbers';

  @override
  String get joinSubmit => 'Join duo';

  @override
  String get joinContinue => 'Continue';

  @override
  String get joinSignedOutHelp => 'We\'ll keep your code while you sign up.';

  @override
  String get joinNotNow => 'Not now';

  @override
  String joinJoined(String name) {
    return 'You\'re in! $name will name your duo and pick its color.';
  }

  @override
  String get joinCodeInvalidFormat => 'Codes are 10 letters and numbers.';

  @override
  String get unlockedOverline => 'NEW COLOR';

  @override
  String unlockedTitle(String color) {
    return '$color unlocked!';
  }

  @override
  String unlockedBody(String name, String color) {
    return 'You and $name now have your own $color page. Want $color across your whole app?';
  }

  @override
  String unlockedCount(int count) {
    return '$count of 3 duo colors unlocked';
  }

  @override
  String unlockedMakeBackground(String color) {
    return 'Make $color my background';
  }

  @override
  String get unlockedKeep => 'Keep my background';

  @override
  String get unlockedChangeLater => 'Change it anytime in Me > App background.';

  @override
  String get backgroundTitle => 'App background';

  @override
  String get backgroundBody =>
      'Pick white or any color you\'ve unlocked. Each duo you make unlocks its color, and each match unlocks a mix.';

  @override
  String get backgroundFromStart => 'Always yours';

  @override
  String backgroundFromDuo(String name) {
    return 'Unlocked by you & $name';
  }

  @override
  String get backgroundFromMatch => 'Unlocked by a match';

  @override
  String get backgroundStillToDiscover => 'STILL TO DISCOVER';

  @override
  String get backgroundLockedDuo => 'Make a duo in this color to unlock it';

  @override
  String backgroundLockedMix(String a, String b) {
    return 'Match a $a duo with a $b duo to unlock it';
  }

  @override
  String get backgroundLocked => 'Locked';

  @override
  String get backgroundSelected => 'Selected';

  @override
  String get meAppBackground => 'App background';

  @override
  String get errorYouHaveThreeDuos => 'You already have 3 duos. Leave one to make a new one.';

  @override
  String get errorFriendHasThreeDuos => 'Your friend already has 3 duos, so they can\'t join another.';

  @override
  String get errorTooManyOpenInvites => 'You have 5 codes waiting. Use one or wait for them to expire.';

  @override
  String get errorDailyInviteLimit => 'That\'s enough codes for today. Try again tomorrow.';

  @override
  String get errorInviteInvalid => 'That code doesn\'t work. Check it with your friend.';

  @override
  String get errorInviteUsed => 'That code was already used. Ask your friend for a new one.';

  @override
  String get errorInviteExpired => 'That code expired. Ask your friend for a new one.';

  @override
  String get errorOwnInvite => 'That\'s your own code. Send it to a friend instead.';

  @override
  String get errorAlreadyADuo => 'You two are already a duo.';

  @override
  String get errorDuoNotFound => 'We couldn\'t find that duo.';

  @override
  String get errorOnlyInviterCanSetUp => 'Your friend sent the invite, so they name the duo.';

  @override
  String get errorAlreadySetUp => 'This duo is already set up.';

  @override
  String get errorDuoNameTooLong => 'Keep the duo name to 40 characters or fewer.';

  @override
  String get errorColorTaken => 'One of you already has a duo in this color. Pick another.';

  @override
  String get errorColorLocked => 'That color isn\'t unlocked yet.';
}
