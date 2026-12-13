import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../l10n/app_localizations.dart';

/// The tilted "You two / Them two" cards with the heart badge from D01. Decorative.
class WelcomeCards extends StatelessWidget {
  const WelcomeCards({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Decorative and fixed-size, so its text does not scale; the real copy below does.
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: const Offset(-64, 0),
                child: Transform.rotate(
                  angle: -7 * math.pi / 180,
                  child: _DuoCard(color: DdColors.pink, label: l10n.welcomeYouTwo),
                ),
              ),
              Transform.translate(
                offset: const Offset(64, 0),
                child: Transform.rotate(
                  angle: 7 * math.pi / 180,
                  child: _DuoCard(color: DdColors.blue, label: l10n.welcomeThemTwo),
                ),
              ),
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: DdColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: DdElevation.small,
                ),
                child: const Icon(Icons.favorite, color: DdColors.pinkStrong, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuoCard extends StatelessWidget {
  const _DuoCard({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 172,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.raised,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _Letter(letter: 'X', color: DdColors.pinkText),
              _Letter(letter: 'O', color: DdColors.blueText),
            ],
          ),
          const SizedBox(height: DdSpace.s3),
          Text(label, style: DdText.title),
        ],
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({required this.letter, required this.color});

  final String letter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DdColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: DdColors.surface, width: 2),
      ),
      child: Text(letter, style: DdText.h3.copyWith(color: color)),
    );
  }
}
