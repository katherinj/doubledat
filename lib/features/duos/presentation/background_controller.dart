import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../profile/data/profile_repository.dart';
import '../data/duos_repository.dart';

part 'background_controller.g.dart';

/// Changes the app background (D04 and D15). The profile refreshes, which re-themes the app.
@riverpod
class BackgroundController extends _$BackgroundController {
  @override
  FutureOr<void> build() {}

  /// Returns true on success.
  Future<bool> setBackground(String color) async {
    state = const AsyncLoading();
    try {
      await ref.read(duosRepositoryProvider).setBackground(color);
      ref.invalidate(myProfileProvider);
      await ref.read(myProfileProvider.future);
      if (!ref.mounted) return true;
      state = const AsyncData(null);
      return true;
    } on Failure catch (failure, stack) {
      if (!ref.mounted) return false;
      state = AsyncError(failure, stack);
      return false;
    }
  }
}
