import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../domain/profile_answers.dart';

/// First name.
class NameQuestion extends StatefulWidget {
  const NameQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  State<NameQuestion> createState() => _NameQuestionState();
}

class _NameQuestionState extends State<NameQuestion> {
  late final _name = TextEditingController(text: widget.answers.firstName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DdStickerField(
    key: const ValueKey('firstName'),
    controller: _name,
    label: AppLocalizations.of(context).profileFirstName,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.givenName],
    inputFormatters: [LengthLimitingTextInputFormatter(40)],
    onChanged: (name) => widget.update((a) => a.copyWith(firstName: name)),
  );
}

/// Birthday as month, day and year. The answer stays empty until the three make a real date.
class BirthdayQuestion extends StatefulWidget {
  const BirthdayQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  State<BirthdayQuestion> createState() => _BirthdayQuestionState();
}

class _BirthdayQuestionState extends State<BirthdayQuestion> {
  late final _month = TextEditingController(text: _padded(widget.answers.birthdate?.month));
  late final _day = TextEditingController(text: _padded(widget.answers.birthdate?.day));
  late final _year = TextEditingController(text: widget.answers.birthdate?.year.toString());
  final _dayFocus = FocusNode();
  final _yearFocus = FocusNode();

  static String? _padded(int? part) => part?.toString().padLeft(2, '0');

  @override
  void dispose() {
    for (final controller in [_month, _day, _year]) {
      controller.dispose();
    }
    _dayFocus.dispose();
    _yearFocus.dispose();
    super.dispose();
  }

  void _changed(String text, {int? full, FocusNode? next}) {
    if (text.length == full) next?.requestFocus();
    final date = birthdayFrom(month: _month.text, day: _day.text, year: _year.text);
    widget.update((a) => a.copyWith(birthdate: date));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.profileBirthday, style: DdSticker.label),
        const SizedBox(height: DdSpace.s2),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _part('birthMonth', _month, l10n.birthdayMonth, l10n.birthdayMonthHint, 2, next: _dayFocus),
            ),
            const SizedBox(width: DdSpace.s3),
            Expanded(
              flex: 3,
              child: _part(
                'birthDay',
                _day,
                l10n.birthdayDay,
                l10n.birthdayDayHint,
                2,
                focus: _dayFocus,
                next: _yearFocus,
              ),
            ),
            const SizedBox(width: DdSpace.s3),
            Expanded(
              flex: 4,
              child: _part('birthYear', _year, l10n.birthdayYear, l10n.birthdayYearHint, 4, focus: _yearFocus),
            ),
          ],
        ),
      ],
    );
  }

  Widget _part(
    String key,
    TextEditingController controller,
    String label,
    String hint,
    int length, {
    FocusNode? focus,
    FocusNode? next,
  }) => DdStickerField(
    key: ValueKey(key),
    controller: controller,
    label: label,
    showLabel: false,
    hint: hint,
    focusNode: focus,
    keyboardType: TextInputType.number,
    textAlign: TextAlign.center,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(length)],
    onChanged: (text) => _changed(text, full: length, next: next),
  );
}

/// The date the three parts make, or null if they don't make one (such as February 30).
DateTime? birthdayFrom({required String month, required String day, required String year}) {
  final (m, d, y) = (int.tryParse(month), int.tryParse(day), int.tryParse(year));
  if (m == null || d == null || y == null || year.length != 4) return null;
  final date = DateTime(y, m, d);
  return date.year == y && date.month == m && date.day == d ? date : null;
}
