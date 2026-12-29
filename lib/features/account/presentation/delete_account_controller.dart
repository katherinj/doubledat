import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../../auth/data/auth_repository.dart';
import '../../photos/data/photos_repository.dart';
import '../data/account_repository.dart';
import '../domain/deletion_reason.dart';

part 'delete_account_controller.freezed.dart';
part 'delete_account_controller.g.dart';

@freezed
abstract class DeleteAccountState with _$DeleteAccountState {
  const factory DeleteAccountState({@Default(false) bool busy, Failure? failure}) = _DeleteAccountState;
}

/// D14 delete account.
@riverpod
class DeleteAccountController extends _$DeleteAccountController {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  /// Deletes the account and signs out; the router then shows Welcome.
  Future<void> delete({DeletionReason? reason, String comment = ''}) async {
    if (state.busy) return;
    state = const DeleteAccountState(busy: true);
    try {
      await ref.read(accountRepositoryProvider).deleteAccount(reason: reason, comment: comment);
      ref.read(analyticsProvider).track(AnalyticsEvent.accountDeletionRequested);
      // Nobody can read my photo files any more (their rows are gone); deleting them now is tidier.
      // Best effort: a failure here must not stop the sign out.
      try {
        await ref.read(photosRepositoryProvider).deleteAllMyFiles();
      } on Failure {
        // Left for the server-side cleanup.
      }
      await ref.read(authRepositoryProvider).signOut();
      if (ref.mounted) state = const DeleteAccountState();
    } on Failure catch (failure) {
      if (ref.mounted) state = DeleteAccountState(failure: failure);
    }
  }
}
