/// Route paths and names, used everywhere instead of string literals.
abstract final class Routes {
  static const welcome = '/';
  static const signIn = '/sign-in';
  static const createAccount = '/create-account';
  static const forgotPassword = '/forgot-password';
  static const setPassword = '/set-password';
  static const loading = '/loading';
  static const profileSetup = '/profile/setup';
  static const join = '/join';
  static const duos = '/duos';
  static const makeDuo = '/make-duo';
  static const duoUnlocked = '/duo-unlocked/:duoId';
  static const me = '/me';
  static const background = '/background';
  static const editProfile = '/edit-profile';
  static const deleteAccount = '/delete-account';
  static const discover = '/discover';
  static const inbox = '/inbox';
  static const match = '/match/:matchId';
  static const chat = '/chat/:matchId';
  static const notifications = '/notifications';

  /// Query parameter on [makeDuo]: the pending duo to set up.
  static const duoIdParam = 'duo';

  static String duoUnlockedFor(String duoId) => '/duo-unlocked/$duoId';

  static String matchFor(String matchId) => '/match/$matchId';

  static String chatFor(String matchId) => '/chat/$matchId';

  static const signedOutOnly = {welcome, signIn, createAccount, forgotPassword};

  /// Screens anyone can open, signed in or not.
  static const open = {join};

  /// Onboarding screens a signed-in person with a profile never stays on.
  static const onboarding = {...signedOutOnly, setPassword, loading, profileSetup};
}

abstract final class RouteNames {
  static const welcome = 'welcome';
  static const signIn = 'signIn';
  static const createAccount = 'createAccount';
  static const forgotPassword = 'forgotPassword';
  static const setPassword = 'setPassword';
  static const loading = 'loading';
  static const profileSetup = 'profileSetup';
  static const join = 'join';
  static const duos = 'duos';
  static const makeDuo = 'makeDuo';
  static const duoUnlocked = 'duoUnlocked';
  static const me = 'me';
  static const background = 'background';
  static const editProfile = 'editProfile';
  static const deleteAccount = 'deleteAccount';
  static const notifications = 'notifications';
  static const discover = 'discover';
  static const inbox = 'inbox';
  static const match = 'match';
  static const chat = 'chat';
}
