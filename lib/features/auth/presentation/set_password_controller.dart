import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../data/auth_repository.dart';
import '../domain/password_rules.dart';
import 'password_gate.dart';

part 'set_password_controller.freezed.dart';
part 'set_password_controller.g.dart';

@freezed
abstract class SetPasswordState with _$SetPasswordState {
  const factory SetPasswordState({@Default(false) bool busy, Failure? failure}) = _SetPasswordState;
}

@riverpod
class SetPasswordController extends _$SetPasswordController {
  @override
  SetPasswordState build() => const SetPasswordState();

  /// On success the password gate opens and the router moves on.
  Future<void> save(String password, String confirmation) async {
    if (state.busy) return;
    if (metPasswordRules(password, confirmation).length < PasswordRule.values.length) {
      state = const SetPasswordState(failure: PasswordRulesFailure());
      return;
    }
    await _run(() => ref.read(authRepositoryProvider).setPassword(password));
  }

  /// Leaving without a password signs out, so nobody ends up in the app without one.
  Future<void> leave() => _run(ref.read(authRepositoryProvider).signOut);

  Future<void> _run(Future<void> Function() action) async {
    state = const SetPasswordState(busy: true);
    final gate = ref.read(passwordGateProvider.notifier);
    try {
      await action();
      gate.setForgotten(false);
      if (ref.mounted) state = const SetPasswordState();
    } on Failure catch (failure) {
      if (ref.mounted) state = SetPasswordState(failure: failure);
    }
  }
}
