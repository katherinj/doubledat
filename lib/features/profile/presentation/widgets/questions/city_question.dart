import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/errors/failure.dart';
import '../../../../../core/errors/failure_messages.dart';
import '../../../../../core/theme/dd_spacing.dart';
import '../../../../../core/theme/dd_sticker.dart';
import '../../../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../../../core/widgets/sticker/dd_sticker_field.dart';
import '../../../../../core/widgets/sticker/dd_sticker_step.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../location/data/current_city.dart';
import '../../../domain/profile_answers.dart';

/// The city someone lives in: found from the phone's location, or typed and looked up when they continue.
class CityQuestion extends ConsumerStatefulWidget {
  const CityQuestion({super.key, required this.answers, required this.update});

  final ProfileAnswers answers;
  final UpdateAnswers update;

  @override
  ConsumerState<CityQuestion> createState() => _CityQuestionState();
}

class _CityQuestionState extends ConsumerState<CityQuestion> {
  late final _city = TextEditingController(text: widget.answers.city);
  var _locating = false;
  Failure? _failure;

  @override
  void didUpdateWidget(CityQuestion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.answers.city != _city.text) _city.text = widget.answers.city;
  }

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _locating = true;
      _failure = null;
    });
    Failure? failure;
    try {
      final place = await ref.read(currentCityProvider).find();
      if (mounted) widget.update((a) => a.copyWith(city: place.name, coordinates: place.coordinates));
    } on Failure catch (e) {
      failure = e;
    }
    if (!mounted) return;
    setState(() {
      _locating = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DdStickerButton.secondary(
          label: l10n.cityUseLocation,
          icon: Icons.location_on,
          loading: _locating,
          onPressed: _locate,
        ),
        const SizedBox(height: DdSpace.s4),
        if (_failure case final failure?) DdStickerError(failureMessage(l10n, failure)),
        Text(l10n.or, textAlign: TextAlign.center, style: DdSticker.label),
        const SizedBox(height: DdSpace.s2),
        DdStickerField(
          key: const ValueKey('city'),
          controller: _city,
          label: l10n.cityLabel,
          hint: l10n.cityHint,
          autocorrect: false,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.addressCity],
          inputFormatters: [LengthLimitingTextInputFormatter(80)],
          onChanged: (city) => widget.update((a) => a.copyWith(city: city, coordinates: null)),
        ),
      ],
    );
  }
}
