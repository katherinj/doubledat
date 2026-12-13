import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/theme/dd_typography.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../duos/presentation/widgets/avatar_pair.dart';
import '../../profile/data/profile_repository.dart';
import '../data/matching_repository.dart';
import '../domain/matching.dart';
import 'duo_names.dart';
import 'widgets/match_cards.dart';
import 'widgets/mix_card.dart';

/// D08 "It's a double!": both duos, the heart, and the color their match mixed.
class MatchScreen extends ConsumerWidget {
  const MatchScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final matches = ref.watch(myMatchesProvider);
    final match = matches.value?.where((m) => m.id == matchId).firstOrNull;
    final background = match == null ? null : DdAppColors.byKey(match.mixColor).tint;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        top: false,
        child: switch (matches) {
          AsyncData() when match != null => _Celebration(match: match),
          AsyncData() => Padding(
            padding: const EdgeInsets.all(DdSpace.s5),
            child: DdMessageState(title: l10n.matchNotFound),
          ),
          AsyncError(:final error, isLoading: false) => Padding(
            padding: const EdgeInsets.all(DdSpace.s5),
            child: DdErrorState(error: error, onRetry: () => ref.invalidate(myMatchesProvider)),
          ),
          _ => const DdLoadingState(),
        },
      ),
    );
  }
}

class _Celebration extends ConsumerWidget {
  const _Celebration({required this.match});

  final DuoMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final myName = ref.watch(myProfileProvider).value?.firstName ?? '';
    final myNames = [myName, partnerName(l10n, match.myDuo)];
    final theirNames = [for (final p in match.theirMembers) p.firstName];
    final myColor = DdAppColors.byKey(match.myDuo.duo.color ?? DdAppColors.white.key);
    final theirColor = DdAppColors.byKey(match.theirDuo.color ?? DdAppColors.white.key);
    final mix = DdAppColors.byKey(match.mixColor);
    final mineName = myDuoDisplayName(l10n, match.myDuo, myName);
    final theirsName = duoDisplayName(l10n, match.theirDuo.name, theirNames);
    (String, String) initials(List<String> names) =>
        (initialOf(names.firstOrNull), initialOf(names.length > 1 ? names[1] : null));

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: DdSpace.s6),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Text(
                    l10n.matchOverline,
                    style: DdText.label.copyWith(color: DdColors.inkMuted, letterSpacing: 1),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: DdSpace.s1 + 2),
                Semantics(
                  header: true,
                  child: Text(l10n.matchTitle, style: DdText.h1, textAlign: TextAlign.center),
                ),
                const SizedBox(height: DdSpace.s2 + 2),
                Text(
                  l10n.matchBody,
                  style: DdText.bodyText.copyWith(color: DdColors.inkMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: DdSpace.s6),
                MatchCards(
                  mine: (name: mineName, initials: initials(myNames), color: myColor.color),
                  theirs: (name: theirsName, initials: initials(theirNames), color: theirColor.color),
                  heartColor: mix.color,
                  label: l10n.matchLabel(mineName, theirsName),
                ),
                const SizedBox(height: DdSpace.s6),
                MixCard(mine: myColor, theirs: theirColor, mix: mix, isNewForMe: match.unlockedMixForMe),
                const Spacer(),
                const SizedBox(height: DdSpace.s6),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: mix.color, foregroundColor: DdColors.ink),
                  onPressed: () => context.goNamed(RouteNames.discover),
                  child: Text(l10n.matchKeepSwiping),
                ),
                const SizedBox(height: DdSpace.s2),
                TextButton(
                  onPressed: () => context.canPop() ? context.pop() : context.goNamed(RouteNames.inbox),
                  child: Text(l10n.matchBackToInbox),
                ),
                const SizedBox(height: DdSpace.s4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
