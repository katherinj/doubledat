import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/auth_repository.dart';

part 'password_gate.g.dart';

/// Whether the signed-in person has to set a password before going on: they don't have one yet, or they're here
/// because they forgot it. The router keeps them on the password screen until then.
@Riverpod(keepAlive: true)
class PasswordGate extends _$PasswordGate {
  var _forgotten = false;

  @override
  bool build() {
    final userId = ref.watch(currentUserIdProvider).value;
    return userId != null && (_forgotten || ref.watch(authRepositoryProvider).needsPassword);
  }

  /// Set before the code of a forgotten password signs someone in, so the app doesn't open first.
  void setForgotten(bool forgotten) {
    _forgotten = forgotten;
    ref.invalidateSelf();
  }
}
