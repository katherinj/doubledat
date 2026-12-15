import '../errors/failure.dart';

/// Where unexpected errors go. Sentry when it is configured (set in main.dart); nowhere otherwise and in tests.
typedef ErrorSink = void Function(Object error, StackTrace stackTrace);

abstract final class ErrorReporter {
  static ErrorSink sink = _ignore;

  static void report(Object error, [StackTrace? stackTrace]) => sink(error, stackTrace ?? StackTrace.current);

  static void _ignore(Object error, StackTrace stackTrace) {}
}

/// For a repository's catch-all: reports an error the app has no typed failure for, then returns
/// [UnknownFailure] for the screen to show friendly copy.
Failure unexpected(Object error) {
  ErrorReporter.report(error);
  return const UnknownFailure();
}
