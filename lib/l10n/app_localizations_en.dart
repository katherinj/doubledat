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
  String get welcomeTagline => 'Two Friends. Two Strangers\nOne Date';

  @override
  String get welcomeCreateAccount => 'Create an account';

  @override
  String get welcomeSignIn => 'Sign in';

  @override
  String welcomeLegal(String terms, String privacy, String cookies) {
    return 'By tapping Create an account or Sign in, you agree to our $terms. Learn how we process your data in our $privacy and $cookies.';
  }

  @override
  String get welcomeTermsLink => 'Terms';

  @override
  String get welcomePrivacyLink => 'Privacy Policy';

  @override
  String get welcomeCookiesLink => 'Cookies Policy';

  @override
  String get errorLinkNotOpened => 'We couldn\'t open that page. Try again.';

  @override
  String get passwordSignInTitle => 'Welcome back';

  @override
  String get passwordSignInSubtitle => 'Sign in with your email and password.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordConfirm => 'Confirm password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordForgot => 'Forgot your password?';

  @override
  String get passwordForgotSubtitle => 'We\'ll send you a code, then you can pick a new password.';

  @override
  String passwordForgotCodeSubtitle(String email) {
    return 'If $email has an account, we sent it a 6-digit code. Type it in below.';
  }

  @override
  String get passwordSetTitle => 'Set a password';

  @override
  String get passwordSetSubtitle => 'You\'ll use it with your email to sign in.';

  @override
  String passwordRuleLength(int count) {
    return 'At least $count characters';
  }

  @override
  String get passwordRuleCommon => 'Not a common password';

  @override
  String get passwordRuleMatch => 'Passwords match';

  @override
  String get passwordPrivacy => 'Double Dat will never ask for your password by text, email or DM.';

  @override
  String get passwordTip => 'Tip: use a password you don\'t use for any other app.';

  @override
  String get errorWrongPassword => 'That email and password don\'t match. Try again, or tap Forgot your password.';

  @override
  String get errorPasswordRules => 'Your password needs to check off everything on the list.';

  @override
  String get errorWeakPassword => 'That password is too easy to guess. Try a different one.';

  @override
  String get errorSamePassword => 'That\'s already your password. Pick a new one.';

  @override
  String get errorSignInAgain => 'It\'s been a while since you signed in. Go back and get a new code.';

  @override
  String get signInTitle => 'What\'s your email?';

  @override
  String get signInSubtitle => 'We\'ll send you a code to confirm it. We only email you about your account.';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInSendCode => 'Send code';

  @override
  String get signInCodeTitle => 'Check your email';

  @override
  String signInCodeSubtitle(String email) {
    return 'We sent a 6-digit code to $email. Type it in below.';
  }

  @override
  String get signInCodeLabel => 'Code';

  @override
  String get signInVerify => 'Verify';

  @override
  String get signInUseDifferentEmail => 'Wrong email? Change it';

  @override
  String get signInResend => 'Didn\'t get a code? Resend code';

  @override
  String get signInCodeResent => 'New code sent';

  @override
  String get back => 'Back';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileBirthday => 'Birthday';

  @override
  String get profilePronouns => 'Pronouns';

  @override
  String get profileAgeRange => 'Age range';

  @override
  String profileAgeRangeValue(int min, int max) {
    return '$min–$max';
  }

  @override
  String get profileAdd => '+ Add';

  @override
  String get profileAddPronounsTitle => 'Add your pronouns';

  @override
  String get profileSelfDescribeTitle => 'Describe your gender';

  @override
  String get profileAddDone => 'Add';

  @override
  String get profileCancel => 'Cancel';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileBio => 'About you';

  @override
  String get profileBioHint => 'A line or two about you. Optional.';

  @override
  String get profileSkipPhotos => 'Skip photos for now';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileEditSubtitle => 'Changes show on every duo you\'re in.';

  @override
  String get profileEditSave => 'Save changes';

  @override
  String get hiddenNeedsYourPhoto => 'Other duos can\'t see you two until you add a photo.';

  @override
  String hiddenNeedsFriendPhoto(String name) {
    return 'Other duos can\'t see you two until $name adds a photo.';
  }

  @override
  String get hiddenAddPhoto => 'Add a photo';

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
  String get datingEveryone => 'Open to everyone';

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
  String get errorIncompleteCode => 'Fill in all 6 numbers.';

  @override
  String get errorEmailUnavailable =>
      'This email can\'t be used right now. If you just deleted your account, try again in a day.';

  @override
  String get errorTooManyRequests => 'Too many tries. Wait a minute, then try again.';

  @override
  String get errorFirstName => 'Enter your first name (up to 40 characters).';

  @override
  String get errorBirthday => 'Enter your birthday as month, day and year.';

  @override
  String get errorUnder18 => 'You need to be 18 or older to use Double Dat.';

  @override
  String get errorLabel => 'Keep it between 1 and 40 characters.';

  @override
  String get errorAgeRange => 'Pick an age range between 18 and 99.';

  @override
  String get errorBio => 'Keep your bio to 300 characters or fewer.';

  @override
  String get errorWordNotAllowed => 'That has a word we don\'t allow. Try saying it another way.';

  @override
  String get errorLabelNotAllowed =>
      'One of your pronouns or identity labels has a word we don\'t allow. Try another one.';

  @override
  String get errorPhotosNotSaved =>
      'Your profile is saved, but a photo didn\'t upload. Try again, or skip it and add photos later from Me.';

  @override
  String get errorNotSignedIn => 'You\'ve been signed out. Sign in again to continue.';

  @override
  String get errorUnknown => 'Something went wrong on our side. Try again.';

  @override
  String get errorDeviceNotVerified =>
      'We couldn\'t confirm this phone is running the Double Dat app. Update the app from the App Store or Google Play, then try again.';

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
  String makeDuoCodeSpoken(String code) {
    return 'Invite code $code';
  }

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
  String get errorTooManyCodeTries => 'That\'s a lot of codes tried. Wait an hour, then try again.';

  @override
  String get joinCodeHint => 'XO and 6 numbers, like XO482913';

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
  String get joinCodeInvalidFormat => 'Codes are XO and 6 numbers.';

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
  String get errorDuoNameNotAllowed => 'That duo name has a word we don\'t allow. Try another one.';

  @override
  String get errorColorTaken => 'One of you already has a duo in this color. Pick another.';

  @override
  String get errorColorLocked => 'That color isn\'t unlocked yet.';

  @override
  String get tabDiscover => 'Discover';

  @override
  String get tabInbox => 'Inbox';

  @override
  String duoPairName(String first, String second) {
    return '$first & $second';
  }

  @override
  String get errorDailyLimit => 'That\'s everyone for today. Come back tomorrow for more duos.';

  @override
  String get errorDuoNotActive => 'This duo is paused, so it can\'t see or like other duos right now.';

  @override
  String get errorDuoGone => 'That duo isn\'t available anymore.';

  @override
  String get errorAlreadyLiked => 'Your duo already liked them.';

  @override
  String get errorAlreadyMatched => 'You\'ve already matched with them.';

  @override
  String get errorLikeGone => 'That like isn\'t waiting anymore.';

  @override
  String get errorNotYourDecision => 'Your friend decides on likes you make.';

  @override
  String get errorVetoClosed => 'The 24 hours are up, so this one is already decided.';

  @override
  String get discoverTitle => 'Discover duos';

  @override
  String get discoverSwipingAs => 'SWIPING AS';

  @override
  String discoverWithFriend(String name) {
    return 'with $name';
  }

  @override
  String discoverSwipingAsLabel(String name) {
    return 'Swipe as your duo with $name';
  }

  @override
  String discoverMiles(int miles) {
    return '$miles mi';
  }

  @override
  String discoverMember(String name, int age) {
    return '$name $age';
  }

  @override
  String get discoverGroupHang => 'Open to group hangs';

  @override
  String get discoverPass => 'Pass';

  @override
  String get discoverLike => 'Like as a duo';

  @override
  String discoverLiked(String name) {
    return 'Liked! $name has 24 hours to OK it.';
  }

  @override
  String get discoverPassed => 'Passed. They won\'t show up again for a while.';

  @override
  String get discoverEmptyTitle => 'No more duos nearby right now';

  @override
  String get discoverEmptyBody => 'New duos join every day. Check back soon.';

  @override
  String get discoverLookAgain => 'Look again';

  @override
  String get discoverNoDuoTitle => 'Make a duo to start discovering';

  @override
  String get discoverNoDuoBody =>
      'You and a friend browse other duos together. Once your duo is set up, it shows up here.';

  @override
  String get discoverLimitTitle => 'That\'s all for today';

  @override
  String get discoverLimitBody => 'You\'ve seen today\'s duos. Come back tomorrow for more.';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get inboxNeedsYourOk => 'NEEDS YOUR OK';

  @override
  String inboxHoursLeft(int hours) {
    return '${hours}h left';
  }

  @override
  String inboxFriendLiked(String friend, String duo) {
    return '$friend liked $duo.';
  }

  @override
  String get inboxGoesThrough => 'It goes through unless you veto.';

  @override
  String get inboxVeto => 'Veto';

  @override
  String get inboxImIn => 'I\'m in';

  @override
  String get inboxVetoed => 'Vetoed. Only you two will ever know.';

  @override
  String get inboxApproved => 'You\'re in! If they like you back, it\'s a double.';

  @override
  String get inboxWaitingOnFriend => 'WAITING ON YOUR FRIEND';

  @override
  String inboxYouLiked(String duo, String myDuo, String friend, int hours) {
    return 'You liked $duo as $myDuo. $friend has ${hours}h to veto.';
  }

  @override
  String get inboxWaitingOnThem => 'WAITING ON THEM';

  @override
  String inboxLikedAs(String duo, String myDuo) {
    return '$duo, liked as $myDuo';
  }

  @override
  String get inboxMatches => 'MATCHES';

  @override
  String inboxMatchedAs(String myDuo) {
    return 'It\'s a double with $myDuo';
  }

  @override
  String get inboxEmptyTitle => 'Nothing waiting';

  @override
  String get inboxEmptyBody => 'When you or your friend like a duo, it shows up here so you can decide together.';

  @override
  String get matchOverline => 'X O X O';

  @override
  String get matchTitle => 'It\'s a double!';

  @override
  String get matchBody => 'All four of you said yes.';

  @override
  String get matchColorsMixed => 'YOUR DUO COLORS JUST MIXED';

  @override
  String get matchSameColor => 'YOU BOTH PICKED THIS COLOR';

  @override
  String get matchNewColor => 'New color unlocked';

  @override
  String get matchKeepSwiping => 'Keep swiping';

  @override
  String get matchBackToInbox => 'Back to inbox';

  @override
  String get matchNotFound => 'This match isn\'t available anymore.';

  @override
  String matchLabel(String mine, String theirs) {
    return '$mine matched with $theirs';
  }

  @override
  String get errorChatGone => 'This chat isn\'t available anymore.';

  @override
  String get errorMessageLength => 'Messages can be 1 to 2,000 characters.';

  @override
  String get errorChatSlowDown => 'That\'s a lot of messages at once. Try again in a minute.';

  @override
  String get matchOpenChat => 'Open your group chat';

  @override
  String chatFourNames(String a, String b, String c, String d) {
    return '$a, $b, $c & $d';
  }

  @override
  String chatColorPill(String mix) {
    return '= your chat color, $mix';
  }

  @override
  String chatColorPillLabel(String mix) {
    return 'Your chat color is $mix';
  }

  @override
  String get chatIcebreaker => 'ICEBREAKER';

  @override
  String get chatIcebreaker1 => 'What\'s the best date you\'ve ever been on?';

  @override
  String get chatIcebreaker2 => 'Trivia, karaoke or mini golf?';

  @override
  String get chatIcebreaker3 => 'What does a perfect Saturday night look like?';

  @override
  String get chatIcebreaker4 => 'Which of you two is the better dancer?';

  @override
  String get chatIcebreaker5 => 'What\'s your go-to order at a taco truck?';

  @override
  String get chatIcebreaker6 => 'What\'s the most fun thing you\'ve done in town lately?';

  @override
  String get chatMessageHint => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String chatBubbleLabel(String name, String body) {
    return '$name: $body';
  }

  @override
  String inboxChatPreview(String name, String body) {
    return '$name: $body';
  }

  @override
  String get inboxChatNew => 'New match. Say hi!';

  @override
  String inboxUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String get chatDeletedUser => 'Deleted user';

  @override
  String get chatLoadOlderFailed => 'Couldn\'t load older messages. Scroll up to try again.';

  @override
  String get moreOptions => 'More options';

  @override
  String reportTitle(String name) {
    return 'Report $name';
  }

  @override
  String get reportMessageTitle => 'Report this message';

  @override
  String reportMessageFrom(String name, String body) {
    return 'From $name: \"$body\"';
  }

  @override
  String get reportBody => 'They won\'t know you reported them. Our team reviews every report within 24 hours.';

  @override
  String get reportReasonsLabel => 'Why are you reporting?';

  @override
  String get reportReasonUnderage => 'Seems under 18';

  @override
  String get reportReasonFakeProfile => 'Fake profile';

  @override
  String get reportReasonHarassment => 'Harassment or hate';

  @override
  String get reportReasonInappropriate => 'Inappropriate content';

  @override
  String get reportReasonSafety => 'Safety concern';

  @override
  String get reportReasonOther => 'Something else';

  @override
  String get reportDetailsHint => 'Anything else we should know? (optional)';

  @override
  String get reportBlockDuo => 'Also block this duo';

  @override
  String reportBlockPerson(String name) {
    return 'Also block $name';
  }

  @override
  String get reportBlockHint => 'Hides you from each other everywhere';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportCancel => 'Cancel';

  @override
  String get reportSentTitle => 'Thanks for telling us';

  @override
  String get reportSentBody =>
      'We\'ll review it within 24 hours. If you\'re ever in danger, contact local emergency services.';

  @override
  String get reportSentBlocked =>
      'You\'ve blocked them, so you won\'t see each other again. We\'ll review your report within 24 hours.';

  @override
  String get reportDone => 'Done';

  @override
  String get chatMenuReport => 'Report or block';

  @override
  String get chatMenuUnmatch => 'Unmatch';

  @override
  String unmatchTitle(String name) {
    return 'Unmatch $name?';
  }

  @override
  String get unmatchBody => 'The chat closes for all four of you. Your chat color stays unlocked.';

  @override
  String get unmatchConfirm => 'Unmatch';

  @override
  String get messageReportHint => 'Report message';

  @override
  String get leaveDuoMenu => 'Leave duo';

  @override
  String leaveDuoTitle(String name) {
    return 'Leave your duo with $name?';
  }

  @override
  String get leaveDuoBody =>
      'This ends the duo for both of you, along with its matches and likes. Your colors stay unlocked.';

  @override
  String get leaveDuoConfirm => 'Leave duo';

  @override
  String get keepIt => 'Keep it';

  @override
  String get errorSafetyGone => 'We couldn\'t find that anymore. It may have already been removed.';

  @override
  String get errorReportInvalid =>
      'That report didn\'t go through. Pick a reason and keep details under 1,000 characters.';

  @override
  String get errorReportLimit =>
      'You\'ve sent a lot of reports today. Try again tomorrow. If you\'re in danger, contact local emergency services.';

  @override
  String get meAccountHeader => 'Account';

  @override
  String get meDownloadData => 'Download my data';

  @override
  String get meDownloadDataHint => 'A copy of everything we store about you';

  @override
  String get meDeleteAccount => 'Delete my account';

  @override
  String get exportReady => 'Your data is ready to save or send.';

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteBody => 'This can\'t be undone. Here\'s what happens:';

  @override
  String get deletePointProfile => 'Your profile, messages and colors are erased.';

  @override
  String get deletePointDuos => 'Your duos end, along with their matches and likes.';

  @override
  String get deletePointFriends => 'Your friends keep the colors you unlocked together.';

  @override
  String get deletePointTiming => 'You\'re signed out right away, and everything is gone within 30 days.';

  @override
  String get deleteWhyTitle => 'Why are you leaving?';

  @override
  String get deleteWhyBody => 'Optional. We save your answer without your name or account.';

  @override
  String get deleteReasonMetSomeone => 'I met someone';

  @override
  String get deleteReasonFewDuos => 'Not enough duos near me';

  @override
  String get deleteReasonMatches => 'I didn\'t like my matches';

  @override
  String get deleteReasonNotWorking => 'Something wasn\'t working';

  @override
  String get deleteReasonPrivacy => 'Privacy or safety';

  @override
  String get deleteReasonBreak => 'Taking a break';

  @override
  String get deleteReasonOther => 'Something else';

  @override
  String get deleteCommentLabel => 'Anything you\'d like to tell us?';

  @override
  String get deleteWord => 'delete';

  @override
  String deleteTypeWord(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get deleteConfirm => 'Delete my account';

  @override
  String get deleteKeep => 'Keep my account';

  @override
  String get errorExportLimit => 'You can download your data 3 times a day. Try again tomorrow.';

  @override
  String get photosTitle => 'Your photos';

  @override
  String get photosMain => 'Main photo';

  @override
  String photosNumber(int number) {
    return 'Photo $number';
  }

  @override
  String get photosAdd => 'Add a photo';

  @override
  String get photosFromLibrary => 'Choose from your photos';

  @override
  String get photosTakePhoto => 'Take a photo';

  @override
  String get photosMakeMain => 'Make main photo';

  @override
  String get photosRemove => 'Remove photo';

  @override
  String get photosUploading => 'Adding your photo';

  @override
  String get photosRejected => 'Hidden: not approved';

  @override
  String get photosEmptyHint =>
      'Add at least one photo of you. Your duos show up in Discover once you and your friend both have one.';

  @override
  String get photosMainHint => 'Your main photo is the one shown first.';

  @override
  String get photosRetry => 'Try again';

  @override
  String get errorPhotoTooMany => 'You already have 6 photos. Remove one to add another.';

  @override
  String get errorPhotoLimit => 'That\'s a lot of photos for one day. Try again tomorrow.';

  @override
  String get errorPhotoInvalid => 'That photo didn\'t work. Try a different one.';

  @override
  String get errorPhotoGone => 'That photo is already gone.';

  @override
  String get errorPhotoAccess => 'Double Dat can\'t open your photos. You can allow it in Settings.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsOpen => 'Notifications';

  @override
  String get notificationsOpenUnread => 'Notifications, new';

  @override
  String get notificationsUnread => 'New';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'Nothing new yet';

  @override
  String get notificationsEmptyBody => 'Likes to review, vetoes and matches show up here.';

  @override
  String notificationLikeToVeto(String friend, String duo) {
    return '$friend liked $duo. Veto?';
  }

  @override
  String notificationLikeVetoed(String friend, String duo) {
    return '$friend vetoed your like for $duo.';
  }

  @override
  String notificationMatch(String duo) {
    return 'It\'s a double! You two matched with $duo.';
  }

  @override
  String notificationMatchNewColor(String duo) {
    return 'It\'s a double! You two matched with $duo, and unlocked a new color.';
  }

  @override
  String notificationMessage(String duo) {
    return 'New messages in your chat with $duo';
  }

  @override
  String get notificationJustNow => 'Just now';

  @override
  String notificationMinutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String notificationHoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String get notificationYesterday => 'Yesterday';

  @override
  String notificationDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String notificationDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get errorLocationNeeded => 'Share your location to see duos nearby.';

  @override
  String get errorLocationUnavailable => 'We couldn\'t find your location. Try again in a moment.';

  @override
  String get errorLocationTooSoon => 'Your location changed a moment ago. Try again in about 15 minutes.';

  @override
  String get locationShareTitle => 'See duos near you';

  @override
  String get locationShareBody =>
      'Share your approximate location and we\'ll show you duos nearby. Other people only ever see a rough distance, like 2 mi.';

  @override
  String get locationShareButton => 'Share my location';

  @override
  String get locationBlockedTitle => 'Location is off for Double Dat';

  @override
  String get locationBlockedBody => 'To see duos nearby, allow location for Double Dat in your phone\'s settings.';

  @override
  String get locationServicesOffTitle => 'Location is off on your phone';

  @override
  String get locationServicesOffBody => 'To see duos nearby, turn on location in your phone\'s settings.';

  @override
  String get locationOpenSettings => 'Open settings';

  @override
  String get discoverEmptyWiden => 'Try widening your distance, or check back soon.';

  @override
  String get discoverChangeDistance => 'Change distance';

  @override
  String get meDistance => 'Distance';

  @override
  String get meDiscoveryRetry => 'We couldn\'t load this. Tap to try again.';

  @override
  String get meStopLocation => 'Stop using my location';

  @override
  String get meStopLocationHint => 'Deletes the location we have for you';

  @override
  String get distanceTitle => 'How far should we look?';

  @override
  String distanceUpTo(int miles) {
    return 'Up to $miles miles';
  }

  @override
  String get stopLocationTitle => 'Stop using your location?';

  @override
  String get stopLocationBody =>
      'We\'ll delete it, and you won\'t see duos in Discover until you share it again. You may need to wait 15 minutes to do that.';

  @override
  String get stopLocationConfirm => 'Stop using it';

  @override
  String get stopLocationDone => 'Your location is deleted.';

  @override
  String get signInPrivacy => 'We never share your email, and your friend and matches can\'t see it.';

  @override
  String get signInEmailHint => 'you@email.com';

  @override
  String get signInCodePrivacy => 'Never share this code. Double Dat will never ask you for it.';

  @override
  String get signInCodeExpiry => 'Codes expire after 10 minutes. Check your spam folder too.';

  @override
  String get signInCodeOnce => 'Each code only works once.';

  @override
  String signInResendIn(String time) {
    return 'Didn\'t get a code? Resend in $time';
  }

  @override
  String get errorGender => 'Pick at least one of Woman, Man or Nonbinary, so we know who to show you to.';

  @override
  String get errorHeight => 'Pick your height.';

  @override
  String get errorCity => 'Add your city.';

  @override
  String get errorSetupPhotos => 'Add at least 2 photos.';

  @override
  String get errorInterests => 'Pick up to 5 interests.';

  @override
  String get errorPrompts => 'Answer at least 1 prompt.';

  @override
  String get errorMeet => 'Pick who you\'d like to meet.';

  @override
  String get errorLookingFor => 'Pick what you\'re looking for.';

  @override
  String get errorLocationDenied =>
      'Double Dat can\'t see your location. Type your city instead, or turn location on in Settings.';

  @override
  String get errorCityNotFound =>
      'We couldn\'t find that city. Check the spelling and your connection, then try again.';

  @override
  String get or => 'or';

  @override
  String setupProgress(int number, int total) {
    return 'Step $number of $total';
  }

  @override
  String get setupLookingForTag => 'What you\'re looking for';

  @override
  String get setupUseAnotherAccount => 'Use another account';

  @override
  String get setupContinue => 'Continue';

  @override
  String get setupFinishProfile => 'Finish profile';

  @override
  String get setupDone => 'Done';

  @override
  String get setupSkip => 'Skip for now';

  @override
  String get setupChangeLater => 'You can change this anytime in Edit profile.';

  @override
  String get setupAboutTitle => 'Tell us about you';

  @override
  String get setupAboutSubtitle => 'This is how you\'ll show up to other duos.';

  @override
  String get setupAboutNote => 'Only your age shows on your profile, never your birthday. You must be 18 or older.';

  @override
  String get setupAboutBirthdayFixed => 'You can\'t change your birthday later, so double-check it.';

  @override
  String get birthdayMonth => 'Birth month';

  @override
  String get birthdayDay => 'Birth day';

  @override
  String get birthdayYear => 'Birth year';

  @override
  String get birthdayMonthHint => 'MM';

  @override
  String get birthdayDayHint => 'DD';

  @override
  String get birthdayYearHint => 'YYYY';

  @override
  String ageConfirmTitle(int age) {
    return 'You\'re $age?';
  }

  @override
  String ageConfirmBody(String date) {
    return 'Born $date. You can\'t change this later.';
  }

  @override
  String get ageConfirmYes => 'Yes, that\'s me';

  @override
  String get ageConfirmFix => 'Fix my birthday';

  @override
  String get setupGenderTitle => 'How do you identify?';

  @override
  String get setupGenderSubtitle => 'Pick what fits you best.';

  @override
  String get genderMore => 'Add your own words';

  @override
  String get genderShow => 'Show my gender on my profile';

  @override
  String get setupHeightTitle => 'How tall are you?';

  @override
  String get setupHeightSubtitle => 'Slide the ruler to your height.';

  @override
  String get setupHeightNote => 'Your height shows on your profile. You can change it later.';

  @override
  String heightMarks(int feet, int inches) {
    return '$feet′ $inches″';
  }

  @override
  String heightWords(int feet, int inches) {
    return '$feet ft $inches in';
  }

  @override
  String heightCm(int cm) {
    return '$cm cm';
  }

  @override
  String get heightNotSet => 'Not set yet';

  @override
  String get heightUnitFeet => 'ft / in';

  @override
  String get heightUnitCm => 'cm';

  @override
  String get heightUseFeet => 'Use feet and inches';

  @override
  String get heightUseCentimeters => 'Use centimeters';

  @override
  String get setupLocationTitle => 'Where do you live?';

  @override
  String get setupLocationSubtitle => 'We\'ll show you duos nearby.';

  @override
  String get setupLocationNote => 'Only your city shows on your profile, never your exact location.';

  @override
  String get cityUseLocation => 'Use my current location';

  @override
  String get cityLabel => 'City';

  @override
  String get cityHint => 'Enter your city';

  @override
  String get setupPhotosTitle => 'Add your photos';

  @override
  String get setupPhotosSubtitle => 'Add at least 2. Group pics are fine, just make sure one shows only you.';

  @override
  String get setupPhotosTip => 'Tip: a pic with your duo bestie is a great way to show your vibe.';

  @override
  String get setupPhotosDrag => 'Hold and drag photos to reorder. Your first photo is your main one.';

  @override
  String get setupPhotosMainTag => 'Main';

  @override
  String get setupLifestyleTitle => 'Your lifestyle';

  @override
  String get setupLifestyleSubtitle => 'All optional. Pick what you want to share.';

  @override
  String get setupLifestyleNote => 'Anything you skip stays off your profile.';

  @override
  String get lifestyleDrinking => 'Drinking';

  @override
  String get lifestyleSmoking => 'Smoking';

  @override
  String get lifestyleCannabis => 'Cannabis';

  @override
  String get lifestyleExercise => 'Working out';

  @override
  String get lifestyleKids => 'Kids';

  @override
  String get lifestyleYes => 'Yes';

  @override
  String get lifestyleSocially => 'Socially';

  @override
  String get lifestyleNo => 'No';

  @override
  String get lifestyleSometimes => 'Sometimes';

  @override
  String get lifestyleOften => 'Often';

  @override
  String get lifestyleRarely => 'Rarely';

  @override
  String get lifestyleHaveKids => 'Have kids';

  @override
  String get lifestyleWantKids => 'Want someday';

  @override
  String get lifestyleNotSure => 'Not sure';

  @override
  String get setupInterestsTitle => 'What are you into?';

  @override
  String get setupInterestsSubtitle => 'Pick up to 5. We use these to suggest double dates.';

  @override
  String interestsPicked(int count, int max) {
    return '$count of $max picked';
  }

  @override
  String get interestBrunch => 'Brunch';

  @override
  String get interestTrivia => 'Trivia night';

  @override
  String get interestKaraoke => 'Karaoke';

  @override
  String get interestHiking => 'Hiking';

  @override
  String get interestConcerts => 'Concerts';

  @override
  String get interestWineBars => 'Wine bars';

  @override
  String get interestBowling => 'Bowling';

  @override
  String get interestMiniGolf => 'Mini golf';

  @override
  String get interestCooking => 'Cooking';

  @override
  String get interestGaming => 'Gaming';

  @override
  String get interestDancing => 'Dancing';

  @override
  String get interestCoffee => 'Coffee';

  @override
  String get interestBeach => 'Beach days';

  @override
  String get interestComedy => 'Comedy shows';

  @override
  String get interestRoadTrips => 'Road trips';

  @override
  String get interestThrifting => 'Thrifting';

  @override
  String get interestYoga => 'Yoga';

  @override
  String get interestSports => 'Sports games';

  @override
  String get setupPromptsTitle => 'Show some personality';

  @override
  String get setupPromptsSubtitle => 'Answer up to 3 prompts so other duos get a feel for you.';

  @override
  String get setupPromptsNote => 'Add at least 1 prompt to finish your profile.';

  @override
  String get promptPick => 'Pick a prompt';

  @override
  String get promptEdit => 'Edit';

  @override
  String get promptHint => 'Your answer';

  @override
  String get promptDone => 'Save answer';

  @override
  String get promptRemove => 'Remove this prompt';

  @override
  String promptLength(int count, int max) {
    return '$count / $max';
  }

  @override
  String get promptIdealDoubleDate => 'Our ideal double date is…';

  @override
  String get promptFriendDescribesMe => 'My best friend would describe me as…';

  @override
  String get promptDuoKnownFor => 'My duo is known for…';

  @override
  String get promptGoToKaraoke => 'My go-to karaoke song is…';

  @override
  String get promptNeverSayNo => 'I\'ll never say no to…';

  @override
  String get promptBestStory => 'Ask me about the time I…';

  @override
  String get promptPerfectSunday => 'My perfect Sunday looks like…';

  @override
  String get promptHiddenTalent => 'My hidden talent is…';

  @override
  String get promptWinMeOver => 'The way to win me over is…';

  @override
  String get promptDebateTopic => 'I\'ll happily debate anyone about…';

  @override
  String get setupMeetTitle => 'Who do you want to meet?';

  @override
  String get setupMeetSubtitle => 'Pick everyone you\'re open to dating. Your duo picks for themselves.';

  @override
  String get setupMeetNote => 'This is never shown on your profile.';

  @override
  String get setupRangeTitle => 'Set your range';

  @override
  String get setupRangeSubtitle => 'Who should show up in your matches?';

  @override
  String get setupRangeNote => 'Your duo\'s settings are combined with yours when you match.';

  @override
  String get rangeDistance => 'Max distance';

  @override
  String rangeMiles(int miles) {
    return '$miles miles';
  }

  @override
  String get rangeLookFarther => 'Show duos a little farther away if I run out';

  @override
  String get setupGoalTitle => 'What are you looking for?';

  @override
  String get setupGoalSubtitle => 'Be honest. It helps us match you with duos on the same page.';

  @override
  String get goalSerious => 'Something serious';

  @override
  String get goalSeriousDetail => 'A long-term relationship';

  @override
  String get goalFun => 'Something fun';

  @override
  String get goalFunDetail => 'Dates, no pressure';

  @override
  String get goalFriends => 'New friends';

  @override
  String get goalFriendsDetail => 'More people to hang with';

  @override
  String get goalUnsure => 'Still figuring it out';

  @override
  String get goalUnsureDetail => 'Open to seeing what happens';

  @override
  String get editHeight => 'Height';

  @override
  String get editPrompts => 'Your prompts';

  @override
  String rangeAge(int age) {
    return 'Age $age';
  }
}
