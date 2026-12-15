import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'profile_setup_controller.dart';
import 'widgets/profile_form.dart';
import 'widgets/setup_photo_slots.dart';

/// D02 Your profile. Name and birthday are added at the top because `complete_profile` requires them.
/// Photos chosen here upload once the profile is saved.
class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key, this.clock = DateTime.now});

  /// Injected so tests can fix "today" for the 18+ check.
  final DateTime Function() clock;

  void _save(WidgetRef ref, ProfileFormValues values) {
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final failure = validateDraft(
      firstName: values.firstName,
      birthdate: values.birthdate,
      ageMin: values.ageMin,
      ageMax: values.ageMax,
      today: clock(),
    );
    final birthdate = values.birthdate;
    if (failure != null || birthdate == null) {
      controller.showFailure(failure ?? const ValidationFailure(ProfileField.birthday));
      return;
    }
    controller.save(
      ProfileDraft(
        firstName: values.firstName,
        birthdate: birthdate,
        pronouns: values.pronouns,
        genderIdentity: values.genderIdentity,
        interestedIn: values.interestedIn,
        ageMin: values.ageMin,
        ageMax: values.ageMax,
        bio: values.bio,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saving = ref.watch(profileSetupControllerProvider);
    final failure = switch (saving) {
      AsyncError(:final Failure error) => error,
      _ => null,
    };

    return Scaffold(
      body: SafeArea(
        child: ProfileForm(
          title: l10n.profileTitle,
          subtitle: l10n.profileSubtitle,
          today: clock(),
          top: SetupPhotoSlots(enabled: !saving.isLoading),
          failure: failure,
          actions: (values) => [
            DdPrimaryButton(label: l10n.profileSave, loading: saving.isLoading, onPressed: () => _save(ref, values())),
            if (failure is PhotosNotSavedFailure && !saving.isLoading)
              TextButton(
                onPressed: ref.read(profileSetupControllerProvider.notifier).finish,
                child: Text(l10n.profileSkipPhotos),
              ),
          ],
        ),
      ),
    );
  }
}
