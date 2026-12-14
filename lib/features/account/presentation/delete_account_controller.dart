import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../../auth/data/auth_repository.dart';
import '../../photos/data/photos_repository.dart';
import '../data/account_repository.dart';

part 'delete_account_controller.freezed.dart';
part 'delete_account_controller.g.dart';

enum DeleteStep { explain, code }

@freezed
abstract class DeleteAccountState with _$DeleteAccountState {
  const factory DeleteAccountState({
    @Default(DeleteStep.explain) DeleteStep step,
    @Default(false) bool busy,
    @Default(false) bool codeResent,

    /// The code was accepted, so a retry after a dropped connection only repeats the deletion.
    @Default(false) bool verified,
    Failure? failure,
  }) = _DeleteAccountState;
}

final _codePattern = RegExp(r'^\d{6}$');

/// D14 delete account: explain, email a fresh code to prove it's you, then delete.
@riverpod
class DeleteAccountController extends _$DeleteAccountController {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  String? get email => ref.read(authRepositoryProvider).currentEmail;

  Future<void> sendCode({bool resend = false}) async {
    final address = email;
    if (address == null) {
      state = state.copyWith(failure: const UnknownFailure());
      return;
    }
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    try {
      await ref.read(authRepositoryProvider).sendCode(address);
      state = state.copyWith(step: DeleteStep.code, busy: false, codeResent: resend, verified: false);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }

  /// Checks the code, deletes the account and signs out; the router then shows Welcome.
  Future<void> confirm(String rawCode) async {
    final address = email;
    final code = rawCode.replaceAll(RegExp(r'\s'), '');
    if (!state.verified && !_codePattern.hasMatch(code)) {
      state = state.copyWith(failure: const InvalidCodeFailure());
      return;
    }
    if (address == null) {
      state = state.copyWith(failure: const UnknownFailure());
      return;
    }
    state = state.copyWith(busy: true, failure: null, codeResent: false);
    final auth = ref.read(authRepositoryProvider);
    try {
      if (!state.verified) {
        await auth.verifyCode(email: address, code: code);
        state = state.copyWith(verified: true);
      }
      await ref.read(accountRepositoryProvider).deleteAccount();
      ref.read(analyticsProvider).track(AnalyticsEvent.accountDeletionRequested);
      // Nobody can read my photo files any more (their rows are gone); deleting them now is tidier.
      // Best effort: a failure here must not stop the sign out.
      try {
        await ref.read(photosRepositoryProvider).deleteAllMyFiles();
      } on Failure {
        // Left for the server-side cleanup.
      }
      await auth.signOut();
    } on AccountFailure catch (failure) {
      // Too long since the code: ask for a new one.
      state = state.copyWith(busy: false, verified: false, failure: failure);
    } on Failure catch (failure) {
      state = state.copyWith(busy: false, failure: failure);
    }
  }
}
