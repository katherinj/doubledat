import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/dd_colors.dart';
import '../../../../core/theme/dd_spacing.dart';
import '../../../../core/theme/dd_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../duos/presentation/widgets/avatar_pair.dart';

/// One person in the chat header: their initial on their duo's color.
typedef ChatPerson = ({String name, Color color});

/// D09's header in the mix color: back, the four people's avatars, the chat's title and their names.
class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.mix,
    required this.people,
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final Color mix;
  final List<ChatPerson> people;
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mix,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(DdRadius.lg)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DdSpace.s4, DdSpace.s2, DdSpace.s4, DdSpace.s4 - 2),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: l10n.back,
                excludeSemantics: true,
                child: Material(
                  color: DdColors.surface.withValues(alpha: 0.7),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: const SizedBox.square(
                      dimension: DdSize.minTouch,
                      child: Icon(Icons.arrow_back, color: DdColors.ink, size: DdSize.iconMedium),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: DdSpace.s3),
              _Avatars(people: people),
              const SizedBox(width: DdSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(title, style: DdText.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    Text(subtitle, style: DdText.caption.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatars extends StatelessWidget {
  const _Avatars({required this.people});

  final List<ChatPerson> people;

  static const _overlap = 8.0;

  @override
  Widget build(BuildContext context) {
    const size = DdSize.chatAvatar;
    return ExcludeSemantics(
      child: SizedBox(
        width: people.isEmpty ? 0 : size + (people.length - 1) * (size - _overlap),
        height: size,
        child: Stack(
          children: [
            for (final (i, person) in people.indexed)
              Positioned(
                left: i * (size - _overlap),
                child: SizedBox.square(
                  dimension: size,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: person.color,
                      shape: BoxShape.circle,
                      border: Border.all(color: DdColors.surface, width: 2),
                    ),
                    child: Center(
                      child: MediaQuery.withNoTextScaling(
                        child: Text(initialOf(person.name), style: DdText.label.copyWith(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
