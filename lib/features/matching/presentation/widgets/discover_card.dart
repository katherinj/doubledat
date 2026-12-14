import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../core/widgets/dd_round_icon_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';
import '../../../photos/presentation/widgets/person_photo.dart';
import '../../domain/matching.dart';
import '../duo_names.dart';

/// A duo on Discover (DD-UXD-001 section 9, Duo card (Discover)): a photo area split between the two
/// friends (their main photos, or initials while a photo loads), then names, distance, ages and pronouns,
/// bio and the group-hang tag.
class DiscoverCard extends StatelessWidget {
  const DiscoverCard({super.key, required this.card, required this.onMore});

  final DiscoverDuo card;

  /// Opens report or block for this duo (DD-UXD-001 D12, reachable from every duo card).
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = DdAppColors.byKey(card.color);
    final names = [for (final m in card.members) m.firstName];
    final bios = [for (final m in card.members) ?m.bio?.trim()].where((b) => b.isNotEmpty).toList();
    final people = [
      for (final m in card.members)
        [if (m.age case final age?) l10n.discoverMember(m.firstName, age) else m.firstName, ...m.pronouns].join(' · '),
    ].join('   ');

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: DdColors.surface,
        borderRadius: BorderRadius.circular(DdRadius.lg),
        boxShadow: DdElevation.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: DdSize.photoSlot,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, member) in card.members.indexed) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        child: _PhotoSlot(
                          name: member.firstName,
                          photo: member.photo,
                          color: i.isEven ? color.color : color.tint,
                        ),
                      ),
                    ],
                  ],
                ),
                Positioned(
                  top: DdSpace.s3,
                  right: DdSpace.s3,
                  child: DdRoundIconButton(label: l10n.moreOptions, icon: Icons.more_horiz, onTap: onMore),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(DdSpace.s4 + 2, DdSpace.s4, DdSpace.s4 + 2, DdSpace.s4 + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(duoDisplayName(l10n, card.duoName, names), style: DdText.h3),
                      ),
                    ),
                    if (card.distanceMiles case final miles?)
                      Text(l10n.discoverMiles(miles), style: DdText.caption.copyWith(color: DdColors.inkMuted)),
                  ],
                ),
                const SizedBox(height: DdSpace.s1),
                Text(people, style: DdText.label.copyWith(color: DdColors.inkMuted)),
                for (final bio in bios) ...[
                  const SizedBox(height: DdSpace.s2),
                  Text(bio, style: DdText.bodySmall.copyWith(color: DdColors.inkMuted)),
                ],
                if (card.groupHangOk) ...[const SizedBox(height: DdSpace.s3), _Tag(label: l10n.discoverGroupHang)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({required this.name, required this.photo, required this.color});

  final String name;
  final String? photo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: PersonPhoto(path: photo, fallback: _initials()),
    );
  }

  Widget _initials() {
    return MediaQuery.withNoTextScaling(
      child: ColoredBox(
        color: color,
        child: Padding(
          padding: const EdgeInsets.only(bottom: DdSpace.s3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: DdSize.unlockSwatch / 2,
                height: DdSize.unlockSwatch / 2,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: DdColors.surface, shape: BoxShape.circle),
                child: Text(initialOf(name), style: DdText.h2),
              ),
              const Spacer(),
              Text(name, style: DdText.overline, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DdSpace.s3, vertical: DdSpace.s1 + 2),
      decoration: BoxDecoration(color: DdColors.blueSoft, borderRadius: BorderRadius.circular(DdRadius.pill)),
      child: Text(label, style: DdText.caption),
    );
  }
}
