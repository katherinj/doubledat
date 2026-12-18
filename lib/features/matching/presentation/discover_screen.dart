import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_messages.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/dd_colors.dart';
import '../../../core/theme/dd_spacing.dart';
import '../../../core/widgets/dd_message_state.dart';
import '../../../core/widgets/dd_primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../location/data/discovery_settings_repository.dart';
import '../../location/presentation/widgets/discover_location_gate.dart';
import '../../photos/presentation/widgets/hidden_duo_notice.dart';
import '../../safety/domain/safety.dart';
import '../../safety/presentation/report_sheet.dart';
import '../data/matching_repository.dart';
import '../domain/matching.dart';
import 'discover_controller.dart';
import 'duo_names.dart';
import 'widgets/discover_actions.dart';
import 'widgets/discover_card.dart';
import 'widgets/discover_empty.dart';
import 'widgets/duo_switcher.dart';
import 'widgets/swipe_card.dart';

/// D06 Discover: browse other duos while "swiping as" one of my duos.
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final swipingAs = ref.watch(swipingAsProvider);
    final duos = ref.watch(swipingDuosProvider).value ?? const <MyDuo>[];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: DdSpace.s5, vertical: DdSpace.s4),
          children: [
            ...switch (swipingAs) {
              AsyncData(value: final myDuo?) => [
                DuoSwitcher(
                  duos: duos,
                  selectedId: myDuo.duo.id,
                  onSelect: ref.read(discoverSelectionProvider.notifier).select,
                ),
                const SizedBox(height: DdSpace.s4),
                HiddenDuoNotice(myDuo: myDuo),
                DiscoverLocationGate(child: _Deck(myDuo: myDuo)),
              ],
              AsyncData() => [
                DdMessageState(
                  title: l10n.discoverNoDuoTitle,
                  body: l10n.discoverNoDuoBody,
                  action: DdPrimaryButton(
                    label: l10n.duosMakeDuo,
                    onPressed: () => context.pushNamed(RouteNames.makeDuo),
                  ),
                ),
              ],
              AsyncError(:final error, isLoading: false) => [
                DdErrorState(error: error, onRetry: () => ref.invalidate(myDuosProvider)),
              ],
              _ => [const DdLoadingState()],
            },
          ],
        ),
      ),
    );
  }
}

/// The top card of my duo's deck with the pass and heart buttons, or the deck's empty, limit or error state.
class _Deck extends ConsumerStatefulWidget {
  const _Deck({required this.myDuo});

  final MyDuo myDuo;

  @override
  ConsumerState<_Deck> createState() => _DeckState();
}

class _DeckState extends ConsumerState<_Deck> {
  bool _busy = false;

  DiscoverDeckProvider get _deck => discoverDeckProvider(widget.myDuo.duo.id);

  Future<void> _decide(DiscoverDuo card, SwipeDirection direction) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final deck = ref.read(_deck.notifier);
    final failure = direction == SwipeDirection.like ? await deck.like(card) : await deck.pass(card);
    if (!mounted) return;
    setState(() => _busy = false);
    final message = switch (failure) {
      final failure? => failureMessage(l10n, failure),
      null when direction == SwipeDirection.like => l10n.discoverLiked(partnerName(l10n, widget.myDuo)),
      null => null,
    };
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    if (direction == SwipeDirection.like && failure == null) ref.invalidate(myLikesProvider);
  }

  /// D12 from the card's ⋯. A reported duo leaves the deck either way; blocked ones never come back.
  Future<void> _report(DiscoverDuo card) async {
    final l10n = AppLocalizations.of(context);
    final name = duoDisplayName(l10n, card.duoName, [for (final m in card.members) m.firstName]);
    final sent = await showReportSheet(context, DuoReport(duoId: card.duoId, name: name));
    if (sent != null && mounted) ref.read(_deck.notifier).dismiss(card);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final deck = ref.watch(_deck);
    void reload() => ref.invalidate(_deck);

    return switch (deck) {
      AsyncData(value: [final card, ...]) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwipeCard(
            key: ValueKey(card.duoId),
            enabled: !_busy,
            onSwipe: (direction) => _decide(card, direction),
            child: DiscoverCard(card: card, onMore: () => _report(card)),
          ),
          const SizedBox(height: DdSpace.s5),
          DiscoverActions(
            heartColor: DdAppColors.byKey(widget.myDuo.duo.color ?? DdAppColors.white.key).color,
            busy: _busy,
            onPass: () => _decide(card, SwipeDirection.pass),
            onLike: () => _decide(card, SwipeDirection.like),
          ),
        ],
      ),
      AsyncData() => DiscoverEmpty(onLookAgain: reload),
      AsyncError(error: MatchingFailure(problem: MatchingProblem.dailyLimit), isLoading: false) => DdMessageState(
        title: l10n.discoverLimitTitle,
        body: l10n.discoverLimitBody,
      ),
      // My location was deleted somewhere else: the retry brings back the screen that asks for it.
      AsyncError(error: MatchingFailure(problem: MatchingProblem.locationNeeded) && final error, isLoading: false) =>
        DdErrorState(
          error: error,
          onRetry: () {
            ref.invalidate(discoverySettingsProvider);
            reload();
          },
        ),
      AsyncError(:final error, isLoading: false) => DdErrorState(error: error, onRetry: reload),
      _ => const DdLoadingState(),
    };
  }
}
