import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_sticker.dart';
import '../../../../core/widgets/sticker/dd_sticker_button.dart';
import '../../../../core/widgets/sticker/dd_sticker_heading.dart';
import '../../../../l10n/app_localizations.dart';

/// Shows how old [birthdate] makes someone, because it can't be changed later. Completes true when that's right.
Future<bool> confirmAge(BuildContext context, {required int age, required DateTime birthdate}) async {
  final right = await showDialog<bool>(
    context: context,
    builder: (_) => _AgeDialog(age: age, birthdate: birthdate),
  );
  return right ?? false;
}

class _AgeDialog extends StatelessWidget {
  const _AgeDialog({required this.age, required this.birthdate});

  final int age;
  final DateTime birthdate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = MaterialLocalizations.of(context).formatShortDate(birthdate);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(DdSpace.s5),
        decoration: DdSticker.box(color: DdSticker.blue, radius: DdSticker.rulerRadius),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DdStickerHeading(l10n.ageConfirmTitle(age)),
              const SizedBox(height: DdSpace.s3),
              Text(l10n.ageConfirmBody(date), textAlign: TextAlign.center, style: DdSticker.label),
              const SizedBox(height: DdSpace.s5),
              DdStickerButton.primary(label: l10n.ageConfirmYes, onPressed: () => Navigator.of(context).pop(true)),
              const SizedBox(height: DdSpace.s3),
              DdStickerButton.secondary(label: l10n.ageConfirmFix, onPressed: () => Navigator.of(context).pop(false)),
            ],
          ),
        ),
      ),
    );
  }
}
