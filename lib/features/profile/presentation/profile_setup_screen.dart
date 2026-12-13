import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profile.dart';
import 'profile_setup_controller.dart';
import 'widgets/age_range_field.dart';
import 'widgets/birthday_field.dart';
import 'widgets/chip_group.dart';
import 'widgets/label_dialog.dart';

/// D02 Your profile, without photos (they come with photo upload and moderation).
/// Name and birthday are added at the top because `complete_profile` requires them.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.clock = DateTime.now});

  /// Injected so tests can fix "today" for the 18+ check.
  final DateTime Function() clock;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _firstName = TextEditingController();
  DateTime? _birthdate;
  final _pronouns = <String>[];
  final _customPronouns = <String>[];
  final _identity = <String>[];
  final _customIdentity = <String>[];
  final _interestedIn = <String>{};
  RangeValues _ages = const RangeValues(24, 32);

  @override
  void dispose() {
    _firstName.dispose();
    super.dispose();
  }

  void _toggle(List<String> list, String value) =>
      setState(() => list.contains(value) ? list.remove(value) : list.add(value));

  void _toggleInterest(String value) => setState(() {
    if (value == _everyone) {
      final all = _interestedIn.length == GenderKeys.all.length;
      _interestedIn
        ..clear()
        ..addAll(all ? const [] : GenderKeys.all);
    } else if (!_interestedIn.remove(value)) {
      _interestedIn.add(value);
    }
  });

  Future<void> _addCustom(List<String> custom, List<String> selected, String title) async {
    final value = await showLabelDialog(context, title: title);
    if (value == null || !mounted) return;
    setState(() {
      if (!custom.contains(value)) custom.add(value);
      if (!selected.contains(value)) selected.add(value);
    });
  }

  void _save() {
    final failure = validateDraft(
      firstName: _firstName.text,
      birthdate: _birthdate,
      ageMin: _ages.start.round(),
      ageMax: _ages.end.round(),
      today: widget.clock(),
    );
    final controller = ref.read(profileSetupControllerProvider.notifier);
    final birthdate = _birthdate;
    if (failure != null || birthdate == null) {
      controller.showFailure(failure ?? const ValidationFailure(ProfileField.birthday));
      return;
    }
    controller.save(
      ProfileDraft(
        firstName: _firstName.text.trim(),
        birthdate: birthdate,
        pronouns: List.of(_pronouns),
        genderIdentity: List.of(_identity),
        interestedIn: GenderKeys.all.where(_interestedIn.contains).toList(),
        ageMin: _ages.start.round(),
        ageMax: _ages.end.round(),
      ),
    );
  }

  static const _everyone = 'everyone';
  static const _presetPronouns = ['she/her', 'he/him', 'they/them'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saving = ref.watch(profileSetupControllerProvider);
    final failure = switch (saving) {
      AsyncError(:final Failure error) => error,
      _ => null,
    };
    Failure? fieldFailure(Set<ProfileField> fields) =>
        failure is ValidationFailure && fields.contains(failure.field) ? failure : null;
    final nameFailure = fieldFailure({ProfileField.firstName});
    final birthdayFailure = fieldFailure({ProfileField.birthday, ProfileField.under18});
    final otherFailure = failure != null && nameFailure == null && birthdayFailure == null ? failure : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6, vertical: DdSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(l10n.profileTitle, style: DdText.h2)),
              const SizedBox(height: DdSpace.s2),
              Text(l10n.profileSubtitle, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
              const SizedBox(height: DdSpace.s6),
              Text(l10n.profileFirstName, style: DdText.label),
              const SizedBox(height: DdSpace.s2),
              TextField(
                key: const ValueKey('firstName'),
                controller: _firstName,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
                maxLength: 40,
                style: DdText.bodyText,
                decoration: InputDecoration(
                  counterText: '',
                  errorText: nameFailure == null ? null : failureMessage(l10n, nameFailure),
                ),
              ),
              const SizedBox(height: DdSpace.s4),
              BirthdayField(
                value: _birthdate,
                today: widget.clock(),
                errorText: birthdayFailure == null ? null : failureMessage(l10n, birthdayFailure),
                onChanged: (date) => setState(() => _birthdate = date),
              ),
              const SizedBox(height: DdSpace.s6),
              ChipGroup(
                label: l10n.profilePronouns,
                options: [
                  for (final p in [..._presetPronouns, ..._customPronouns]) (p, p),
                ],
                isSelected: _pronouns.contains,
                onToggle: (v) => _toggle(_pronouns, v),
                addLabel: l10n.profileAdd,
                onAdd: () => _addCustom(_customPronouns, _pronouns, l10n.profileAddPronounsTitle),
              ),
              const SizedBox(height: DdSpace.s5),
              ChipGroup(
                label: l10n.profileIAm,
                options: [
                  (GenderKeys.woman, l10n.genderWoman),
                  (GenderKeys.man, l10n.genderMan),
                  (GenderKeys.nonbinary, l10n.genderNonbinary),
                  for (final c in _customIdentity) (c, c),
                ],
                isSelected: _identity.contains,
                onToggle: (v) => _toggle(_identity, v),
                addLabel: l10n.profileSelfDescribe,
                onAdd: () => _addCustom(_customIdentity, _identity, l10n.profileSelfDescribeTitle),
              ),
              const SizedBox(height: DdSpace.s5),
              ChipGroup(
                label: l10n.profileInterestedIn,
                options: [
                  (GenderKeys.woman, l10n.datingWomen),
                  (GenderKeys.man, l10n.datingMen),
                  (GenderKeys.nonbinary, l10n.datingNonbinary),
                  (_everyone, l10n.datingEveryone),
                ],
                isSelected: (v) =>
                    v == _everyone ? _interestedIn.length == GenderKeys.all.length : _interestedIn.contains(v),
                onToggle: _toggleInterest,
              ),
              const SizedBox(height: DdSpace.s5),
              AgeRangeField(values: _ages, onChanged: (v) => setState(() => _ages = v)),
              const SizedBox(height: DdSpace.s6),
              if (otherFailure != null) ...[
                Text(failureMessage(l10n, otherFailure), style: DdText.caption.copyWith(color: DdColors.danger)),
                const SizedBox(height: DdSpace.s3),
              ],
              DdPrimaryButton(label: l10n.profileSave, loading: saving.isLoading, onPressed: _save),
              const SizedBox(height: DdSpace.s8),
            ],
          ),
        ),
      ),
    );
  }
}
