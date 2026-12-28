import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../location/data/discovery_settings_repository.dart';
import '../data/profile_repository.dart';
import '../domain/profile_answers.dart';
import 'edit_profile_controller.dart';
import 'widgets/edit_profile_form.dart';

/// Edit profile, opened from Me: every sign-up answer except the birthday, which can't be changed, plus pronouns
/// and "About you". Photos and distance are edited on Me itself.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  void _close(BuildContext context) => context.canPop() ? context.pop() : context.goNamed(RouteNames.me);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider);
    final settings = ref.watch(discoverySettingsProvider);

    ref.listen(editProfileControllerProvider, (_, next) {
      if (next case AsyncData(value: true)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
        _close(context);
      }
    });

    // Kept while saving, so the form and what was typed stay put when the profile refreshes.
    if ((profile, settings) case (AsyncValue(value: final p?), AsyncValue(value: final s?))) {
      return EditProfileForm(initial: ProfileAnswers.from(p, s), onClose: () => _close(context));
    }
    void retry() => ref
      ..invalidate(myProfileProvider)
      ..invalidate(discoverySettingsProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: () => _close(context)),
      ),
      body: SafeArea(
        child: switch ((profile, settings)) {
          (AsyncError(:final error, isLoading: false), _) ||
          (_, AsyncError(:final error, isLoading: false)) => DdErrorState(error: error, onRetry: retry),
          (AsyncData(value: null), _) => DdErrorState(error: const NotSignedInFailure(), onRetry: retry),
          _ => const DdLoadingState(),
        },
      ),
    );
  }
}
