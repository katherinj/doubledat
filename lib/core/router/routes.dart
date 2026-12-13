/// Route paths and names, used everywhere instead of string literals.
abstract final class Routes {
  static const welcome = '/';
  static const signIn = '/sign-in';
  static const loading = '/loading';
  static const profileSetup = '/profile/setup';
  static const me = '/me';

  static const signedOutOnly = {welcome, signIn};
}

abstract final class RouteNames {
  static const welcome = 'welcome';
  static const signIn = 'signIn';
  static const loading = 'loading';
  static const profileSetup = 'profileSetup';
  static const me = 'me';
}
