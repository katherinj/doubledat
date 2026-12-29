import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../data/auth_repository.dart';
import '../domain/email.dart';

part 'sign_in_controller.freezed.dart';
part 'sign_in_controller.g.dart';

@freezed
abstract class SignInState with _$SignInState {
  const factory SignInState({@Default(false) bool busy, Failure? failure}) = _SignInState;
}

@riverpod
class SignInController extends _$SignInController {
  @override
  SignInState build() => const SignInState();

  /// On success the auth state changes and the router moves on.
  Future<void> signIn(String rawEmail, String password) async {
    if (state.busy) return;
    final email = emailFrom(rawEmail);
    if (email == null) {
      state = const SignInState(failure: InvalidEmailFailure());
      return;
    }
    if (password.isEmpty) {
      state = const SignInState(failure: WrongPasswordFailure());
      return;
    }
    state = const SignInState(busy: true);
    try {
      await ref.read(authRepositoryProvider).signIn(email: email, password: password);
      if (ref.mounted) state = const SignInState();
    } on Failure catch (failure) {
      if (ref.mounted) state = SignInState(failure: failure);
    }
  }
}
