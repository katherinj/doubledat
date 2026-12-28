import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../data/auth_repository.dart';

part 'sign_in_controller.freezed.dart';
part 'sign_in_controller.g.dart';

enum SignInStep { email, code }

@freezed
abstract class SignInState with _$SignInState {
  const factory SignInState({
    @Default(SignInStep.email) SignInStep step,
    @Default('') String email,
    @Default(false) bool busy,
    @Default(false) bool codeResent,

    /// How many codes went out, so the resend wait starts over with each.
    @Default(0) int codesSent,
    Failure? failure,
  }) = _SignInState;
}

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _codePattern = RegExp(r'^\d{6}$');

@riverpod
class SignInController extends _$SignInController {
  @override
  SignInState build() => const SignInState();

  Future<void> sendCode(String rawEmail) async {
    final email = rawEmail.trim().toLowerCase();
    if (!_emailPattern.hasMatch(email)) {
      state = state.copyWith(failure: const InvalidEmailFailure());
      return;
    }
    state = state.copyWith(email: email, busy: true, failure: null, codeResent: false);
    try {
      await ref.read(authRepositoryProvider).sendCode(email);
      state = state.copyWith(step: SignInStep.code, busy: false, codesSent: state.codesSent + 1);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  Future<void> resendCode() async {
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    try {
      await ref.read(authRepositoryProvider).sendCode(state.email);
      state = state.copyWith(busy: false, codeResent: true, codesSent: state.codesSent + 1);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  /// On success the auth state changes and the router moves on.
  Future<void> verify(String rawCode) async {
    // The sixth digit already sends the code; a tap at the same moment shouldn't send it twice.
    if (state.busy) return;
    final code = rawCode.replaceAll(RegExp(r'\s'), '');
    if (!_codePattern.hasMatch(code)) {
      state = state.copyWith(failure: const InvalidCodeFailure());
      return;
    }
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    try {
      await ref.read(authRepositoryProvider).verifyCode(email: state.email, code: code);
      state = state.copyWith(busy: false);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  void useDifferentEmail() => state = const SignInState();
}
