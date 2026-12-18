import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/analytics.dart';
import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../location/data/discovery_settings_repository.dart';
import '../data/matching_repository.dart';
import '../domain/matching.dart';

part 'discover_controller.g.dart';

/// The duo I'm "swiping as" on Discover. Null means the first active duo.
@Riverpod(keepAlive: true)
class DiscoverSelection extends _$DiscoverSelection {
  @override
  String? build() => null;

  void select(String duoId) => state = duoId;
}

/// My active duos, the ones that can swipe.
@riverpod
Future<List<MyDuo>> swipingDuos(Ref ref) async {
  final duos = await ref.watch(myDuosProvider.future);
  return [
    for (final d in duos)
      if (d.duo.status == DuoStatus.active) d,
  ];
}

/// The selected swiping duo, falling back to the first active one; null when I have none.
@riverpod
Future<MyDuo?> swipingAs(Ref ref) async {
  final duos = await ref.watch(swipingDuosProvider.future);
  if (duos.isEmpty) return null;
  final selected = ref.watch(discoverSelectionProvider);
  return duos.where((d) => d.duo.id == selected).firstOrNull ?? duos.first;
}

/// The cards left to decide on for one of my duos. A card leaves the deck once a like or pass succeeds.
@riverpod
class DiscoverDeck extends _$DiscoverDeck {
  @override
  Future<List<DiscoverDuo>> build(String myDuoId) async {
    final matching = ref.watch(matchingRepositoryProvider);
    // A new distance means a new deck.
    await ref.watch(discoverySettingsProvider.future);
    return matching.discover(myDuoId);
  }

  /// Likes the card for my duo. Returns the failure to show, or null on success.
  Future<Failure?> like(DiscoverDuo card) => _decide(
    card,
    AnalyticsEvent.duoLiked,
    () => ref.read(matchingRepositoryProvider).like(fromDuo: myDuoId, toDuo: card.duoId),
  );

  /// Passes on the card. Returns the failure to show, or null on success.
  Future<Failure?> pass(DiscoverDuo card) => _decide(
    card,
    AnalyticsEvent.duoPassed,
    () => ref.read(matchingRepositoryProvider).pass(fromDuo: myDuoId, toDuo: card.duoId),
  );

  Future<Failure?> _decide(DiscoverDuo card, AnalyticsEvent event, Future<void> Function() call) async {
    try {
      await call();
      ref.read(analyticsProvider).track(event);
      _remove(card);
      return null;
    } on MatchingFailure catch (failure) {
      // Already decided elsewhere (by my friend, or a match): the card is done either way.
      if (failure.problem case MatchingProblem.alreadyLiked || MatchingProblem.alreadyMatched) _remove(card);
      return failure;
    } on Failure catch (failure) {
      return failure;
    }
  }

  /// Takes a card out of the deck without deciding on it, after it was reported.
  void dismiss(DiscoverDuo card) => _remove(card);

  void _remove(DiscoverDuo card) {
    if (!ref.mounted) return;
    final cards = state.value;
    if (cards == null) return;
    state = AsyncData([
      for (final c in cards)
        if (c.duoId != card.duoId) c,
    ]);
  }
}
