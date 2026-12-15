import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';
import 'profile_setup_controller.dart';
import 'widgets/profile_form.dart';

/// Edit profile, opened from Me: the D02 fields filled in with my answers. The birthday is left out because it
/// can't be changed; photos are edited on Me itself.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  void _save(WidgetRef ref, ProfileFormValues values) {
    final controller = ref.read(editProfileControllerProvider.notifier);
    final failure = validateEdit(firstName: values.firstName, ageMin: values.ageMin, ageMax: values.ageMax);
    if (failure != null) {
      controller.showFailure(failure);
      return;
    }
    controller.save(
      ProfileEdit(
        firstName: values.firstName,
        pronouns: values.pronouns,
        genderIdentity: values.genderIdentity,
        interestedIn: values.interestedIn,
        ageMin: values.ageMin,
        ageMax: values.ageMax,
        bio: values.bio,
      ),
    );
  }

  void _close(BuildContext context) => context.canPop() ? context.pop() : context.goNamed(RouteNames.me);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider);
    final saving = ref.watch(editProfileControllerProvider);

    ref.listen(editProfileControllerProvider, (_, next) {
      if (next case AsyncData(value: true)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
        _close(context);
      }
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back), tooltip: l10n.back, onPressed: () => _close(context)),
      ),
      body: SafeArea(
        child: switch (profile) {
          // Kept while saving, so the form and what was typed stay put when the profile refreshes.
          AsyncValue(value: final p?) => ProfileForm(
            title: l10n.profileEditTitle,
            subtitle: l10n.profileEditSubtitle,
            initial: p,
            failure: switch (saving) {
              AsyncError(:final Failure error) => error,
              _ => null,
            },
            actions: (values) => [
              DdPrimaryButton(
                label: l10n.profileEditSave,
                loading: saving.isLoading,
                onPressed: () => _save(ref, values()),
              ),
            ],
          ),
          AsyncError(:final error, isLoading: false) => DdErrorState(
            error: error,
            onRetry: () => ref.invalidate(myProfileProvider),
          ),
          AsyncData() => DdErrorState(
            error: const NotSignedInFailure(),
            onRetry: () => ref.invalidate(myProfileProvider),
          ),
          _ => const DdLoadingState(),
        },
      ),
    );
  }
}
