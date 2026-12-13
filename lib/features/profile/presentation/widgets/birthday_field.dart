import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';

/// Birthday picker styled as a text input. Opens the platform date picker.
class BirthdayField extends StatelessWidget {
  const BirthdayField({super.key, required this.value, required this.today, required this.onChanged, this.errorText});

  final DateTime? value;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime(today.year - 25, today.month, today.day),
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = value;
    final text = date == null ? l10n.profileBirthdayHint : DateFormat.yMMMMd().format(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.profileBirthday, style: DdText.label),
        const SizedBox(height: DdSpace.s2),
        Semantics(
          button: true,
          label: l10n.profileBirthday,
          value: date == null ? null : text,
          child: InkWell(
            key: const ValueKey('birthday'),
            borderRadius: BorderRadius.circular(DdRadius.md),
            onTap: () => _pick(context),
            child: InputDecorator(
              isEmpty: date == null,
              decoration: InputDecoration(errorText: errorText, errorMaxLines: 3),
              child: ExcludeSemantics(
                child: Text(text, style: DdText.bodyText.copyWith(color: date == null ? DdColors.inkMuted : null)),
              ),
            ),
          ),
        ),
        if (errorText == null) ...[
          const SizedBox(height: DdSpace.s1),
          Text(l10n.profileBirthdayHelp, style: DdText.caption),
        ],
      ],
    );
  }
}
