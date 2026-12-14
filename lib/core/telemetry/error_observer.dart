import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failure.dart';
import 'error_reporter.dart';

/// Reports errors that escape a provider without becoming a typed [Failure]: those are bugs. Typed failures are
/// expected (no network, a limit reached) and shown to the user, so they are not reported.
final class ErrorObserver extends ProviderObserver {
  const ErrorObserver();

  @override
  void providerDidFail(ProviderObserverContext context, Object error, StackTrace stackTrace) {
    if (error is Failure) return;
    ErrorReporter.report(error, stackTrace);
  }
}
