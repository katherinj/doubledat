import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/profile.dart';
import 'age_range_field.dart';
import 'birthday_field.dart';
import 'chip_group.dart';
import 'label_dialog.dart';

/// What the form holds when the person taps the button. [birthdate] is null when the form doesn't ask for it.
typedef ProfileFormValues = ({
  String firstName,
  DateTime? birthdate,
  List<String> pronouns,
  List<String> genderIdentity,
  List<String> interestedIn,
  int ageMin,
  int ageMax,
  String? bio,
});

/// The D02 Your profile fields, used to set up a profile and to edit it from Me. The birthday is asked only
/// during setup: it can't be changed afterwards.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.title,
    required this.subtitle,
    this.initial,
    this.today,
    this.top,
    required this.failure,
    required this.actions,
  });

  final String title;
  final String subtitle;

  /// The profile to start from when editing.
  final Profile? initial;

  /// "Today" for the birthday picker; the birthday field shows only when this is set.
  final DateTime? today;

  /// Shown between the subtitle and the name, such as the photo slots.
  final Widget? top;

  /// The last failure: shown under its field, or above the buttons if it isn't about one field.
  final Failure? failure;

  /// The buttons, given the form's values when built.
  final List<Widget> Function(ProfileFormValues Function() values) actions;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final _firstName = TextEditingController(text: widget.initial?.firstName);
  late final _bio = TextEditingController(text: widget.initial?.bio);
  DateTime? _birthdate;
  late final _pronouns = [...?widget.initial?.pronouns];
  late final _customPronouns = [
    for (final p in _pronouns)
      if (!_presetPronouns.contains(p)) p,
  ];
  late final _identity = [...?widget.initial?.genderIdentity];
  late final _customIdentity = [
    for (final g in _identity)
      if (!GenderKeys.all.contains(g)) g,
  ];
  late final _interestedIn = {...?widget.initial?.interestedIn};
  late RangeValues _ages = switch (widget.initial) {
    final p? => RangeValues(p.ageMin.toDouble(), p.ageMax.toDouble()),
    null => const RangeValues(24, 32),
  };

  static const _everyone = 'everyone';
  static const _presetPronouns = ['she/her', 'he/him', 'they/them'];

  @override
  void dispose() {
    _firstName.dispose();
    _bio.dispose();
    super.dispose();
  }

  ProfileFormValues _values() => (
    firstName: _firstName.text.trim(),
    birthdate: _birthdate,
    pronouns: List.of(_pronouns),
    genderIdentity: List.of(_identity),
    interestedIn: GenderKeys.all.where(_interestedIn.contains).toList(),
    ageMin: _ages.start.round(),
    ageMax: _ages.end.round(),
    bio: switch (_bio.text.trim()) {
      '' => null,
      final bio => bio,
    },
  );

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = widget.failure;
    Failure? fieldFailure(Set<ProfileField> fields) =>
        failure is ValidationFailure && fields.contains(failure.field) ? failure : null;
    final nameFailure = fieldFailure({ProfileField.firstName});
    final birthdayFailure = fieldFailure({ProfileField.birthday, ProfileField.under18});
    final bioFailure = fieldFailure({ProfileField.bio});
    final otherFailure = nameFailure == null && birthdayFailure == null && bioFailure == null ? failure : null;
    final today = widget.today;
    String? message(Failure? f) => f == null ? null : failureMessage(l10n, f);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6, vertical: DdSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(widget.title, style: DdText.h2)),
          const SizedBox(height: DdSpace.s2),
          Text(widget.subtitle, style: DdText.bodyText.copyWith(color: DdColors.inkMuted)),
          const SizedBox(height: DdSpace.s6),
          if (widget.top case final top?) ...[top, const SizedBox(height: DdSpace.s6)],
          Text(l10n.profileFirstName, style: DdText.label),
          const SizedBox(height: DdSpace.s2),
          TextField(
            key: const ValueKey('firstName'),
            controller: _firstName,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.givenName],
            maxLength: 40,
            style: DdText.bodyText,
            decoration: InputDecoration(counterText: '', errorText: message(nameFailure)),
          ),
          if (today != null) ...[
            const SizedBox(height: DdSpace.s4),
            BirthdayField(
              value: _birthdate,
              today: today,
              errorText: message(birthdayFailure),
              onChanged: (date) => setState(() => _birthdate = date),
            ),
          ],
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
          const SizedBox(height: DdSpace.s5),
          Text(l10n.profileBio, style: DdText.label),
          const SizedBox(height: DdSpace.s2),
          TextField(
            key: const ValueKey('bio'),
            controller: _bio,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 5,
            maxLength: 300,
            style: DdText.bodyText,
            decoration: InputDecoration(hintText: l10n.profileBioHint, errorText: message(bioFailure)),
          ),
          const SizedBox(height: DdSpace.s6),
          if (otherFailure != null) ...[
            Text(failureMessage(l10n, otherFailure), style: DdText.caption.copyWith(color: DdColors.danger)),
            const SizedBox(height: DdSpace.s3),
          ],
          ...widget.actions(_values),
          const SizedBox(height: DdSpace.s8),
        ],
      ),
    );
  }
}
