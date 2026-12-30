import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../data/auth_repository.dart';
import '../domain/email.dart';
import 'password_gate.dart';

part 'email_code_controller.freezed.dart';
part 'email_code_controller.g.dart';

enum EmailCodeStep { email, code }

/// What the code is for. Either way, choosing a password comes next.
enum EmailCodePurpose { createAccount, forgotPassword }

@freezed
abstract class EmailCodeState with _$EmailCodeState {
  const factory EmailCodeState({
    @Default(EmailCodeStep.email) EmailCodeStep step,
    @Default('') String email,
    @Default(false) bool busy,
    @Default(false) bool codeResent,

    /// How many codes went out, so the resend wait starts over with each.
    @Default(0) int codesSent,
    Failure? failure,
  }) = _EmailCodeState;
}

final _codePattern = RegExp(r'^\d{6}$');

@riverpod
class EmailCodeController extends _$EmailCodeController {
  @override
  EmailCodeState build(EmailCodePurpose purpose) => const EmailCodeState();

  Future<void> sendCode(String rawEmail) async {
    final email = emailFrom(rawEmail);
    if (email == null) {
      state = state.copyWith(failure: const InvalidEmailFailure());
      return;
    }
    state = state.copyWith(email: email, busy: true, failure: null, codeResent: false);
    try {
      await _send(email);
      state = state.copyWith(step: EmailCodeStep.code, busy: false, codesSent: state.codesSent + 1);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  Future<void> _send(String email) =>
      ref.read(authRepositoryProvider).sendCode(email, createAccount: purpose == EmailCodePurpose.createAccount);

  Future<void> resendCode() async {
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    try {
      await _send(state.email);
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
      state = state.copyWith(failure: const IncompleteCodeFailure());
      return;
    }
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    final gate = ref.read(passwordGateProvider.notifier);
    if (purpose == EmailCodePurpose.forgotPassword) gate.setForgotten(true);
    try {
      await ref.read(authRepositoryProvider).verifyCode(email: state.email, code: code);
      if (ref.mounted) state = state.copyWith(busy: false);
    } on Failure catch (failure) {
      gate.setForgotten(false);
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  void useDifferentEmail() => state = const EmailCodeState();
}
