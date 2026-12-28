import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../profile/domain/profile.dart';
import '../domain/matching.dart';

part 'matching_repository.g.dart';

abstract interface class MatchingRepository {
  /// Duo cards for one of my active duos (`discover_duos`).
  Future<List<DiscoverDuo>> discover(String myDuoId);

  /// Likes [toDuo] for [fromDuo] (`like_duo`). The like waits 24 hours for my friend's veto.
  Future<void> like({required String fromDuo, required String toDuo});

  /// Hides [toDuo] from [fromDuo]'s Discover for 90 days (`pass_duo`).
  Future<void> pass({required String fromDuo, required String toDuo});

  /// My duos' likes that are still waiting (`my_likes`).
  Future<List<DuoLike>> fetchMyLikes();

  /// Vetoes a like my friend made (`veto_like`).
  Future<void> veto(String likeId);

  /// Approves a like my friend made (`approve_like`). Returns the match id if it made a match.
  Future<String?> approve(String likeId);

  /// Active matches of my duos, newest first.
  Future<List<DuoMatch>> fetchMatches();
}

class SupabaseMatchingRepository implements MatchingRepository {
  SupabaseMatchingRepository(this._client, this._duos);

  final SupabaseClient _client;
  final DuosRepository _duos;

  @override
  Future<List<DiscoverDuo>> discover(String myDuoId) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('discover_duos', params: {'p_duo_id': myDuoId});
    return [for (final row in rows) DiscoverDuo.fromJson(Map<String, Object?>.from(row as Map))];
  });

  @override
  Future<void> like({required String fromDuo, required String toDuo}) =>
      _guard(() => _client.rpc<String>('like_duo', params: {'p_from_duo': fromDuo, 'p_to_duo': toDuo}));

  @override
  Future<void> pass({required String fromDuo, required String toDuo}) =>
      _guard(() => _client.rpc<void>('pass_duo', params: {'p_from_duo': fromDuo, 'p_to_duo': toDuo}));

  @override
  Future<List<DuoLike>> fetchMyLikes() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_likes');
    return [for (final row in rows) DuoLike.fromJson(Map<String, Object?>.from(row as Map))];
  });

  @override
  Future<void> veto(String likeId) => _guard(() => _client.rpc<void>('veto_like', params: {'p_like_id': likeId}));

  @override
  Future<String?> approve(String likeId) =>
      _guard(() => _client.rpc<String?>('approve_like', params: {'p_like_id': likeId}));

  @override
  Future<List<DuoMatch>> fetchMatches() => _guard(() async {
    final myDuos = await _duos.fetchMyDuos();
    if (myDuos.isEmpty) return const <DuoMatch>[];
    final mine = {for (final d in myDuos) d.duo.id: d};

    final rows = await _client.from('matches').select().eq('status', 'active').order('created_at', ascending: false);
    final matches = [
      for (final row in rows)
        if (mine.containsKey(row['duo_low']) || mine.containsKey(row['duo_high'])) row,
    ];
    if (matches.isEmpty) return const <DuoMatch>[];

    String theirId(Map<String, dynamic> m) => (mine.containsKey(m['duo_low']) ? m['duo_high'] : m['duo_low']) as String;
    final theirIds = matches.map(theirId).toSet().toList();
    final theirDuos = {
      for (final row in await _client.from('duos').select().inFilter('id', theirIds))
        row['id'] as String: Duo.fromJson(row),
    };
    final memberIds = theirDuos.values.expand((d) => [d.memberA, d.memberB]).toSet().toList();
    final profiles = {
      for (final row in await _client.from('profiles').select(sharedProfileColumns).inFilter('id', memberIds))
        row['id'] as String: Profile.fromJson(row),
    };
    final unlockedBy = {
      for (final row
          in await _client.from('unlocked_colors').select('color, source_match').not('source_match', 'is', null))
        row['color'] as String: row['source_match'] as String?,
    };

    return [
      for (final m in matches)
        if ((mine[m['duo_low']] ?? mine[m['duo_high']], theirDuos[theirId(m)]) case (final myDuo?, final theirs?))
          DuoMatch(
            id: m['id'] as String,
            myDuo: myDuo,
            theirDuo: theirs,
            theirMembers: [?profiles[theirs.memberA], ?profiles[theirs.memberB]],
            mixColor: m['mix_color'] as String,
            createdAt: DateTime.parse(m['created_at'] as String),
            unlockedMixForMe: unlockedBy[m['mix_color']] == m['id'],
          ),
    ];
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapMatchingException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts a Discover, like or match RPC error into a typed failure. The messages are the guard messages
/// raised in supabase/migrations/20261213020000_discover_likes_matches.sql and 20261231000000_discover_distance.sql.
Failure mapMatchingException(PostgrestException e) => switch ((e.code, e.message)) {
  ('54000', _) => const MatchingFailure(MatchingProblem.dailyLimit),
  ('42501', 'duo not found') => const MatchingFailure(MatchingProblem.duoNotFound),
  ('42501', 'like not found') => const MatchingFailure(MatchingProblem.likeNotFound),
  ('42501', 'only your friend can decide on this like') => const MatchingFailure(MatchingProblem.notYourDecision),
  ('42501', _) => const NotSignedInFailure(),
  ('22023', "this duo isn't active") => const MatchingFailure(MatchingProblem.duoNotActive),
  ('22023', 'your duo already liked this duo') => const MatchingFailure(MatchingProblem.alreadyLiked),
  ('22023', 'you already matched with this duo') => const MatchingFailure(MatchingProblem.alreadyMatched),
  ('22023', 'the veto window has closed') => const MatchingFailure(MatchingProblem.vetoWindowClosed),
  ('22023', 'location needed') => const MatchingFailure(MatchingProblem.locationNeeded),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
MatchingRepository matchingRepository(Ref ref) =>
    SupabaseMatchingRepository(Supabase.instance.client, ref.watch(duosRepositoryProvider));

/// My duos' waiting likes; empty when signed out.
@riverpod
Future<List<DuoLike>> myLikes(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return const [];
  return ref.watch(matchingRepositoryProvider).fetchMyLikes();
}

/// My duos' active matches; empty when signed out.
@riverpod
Future<List<DuoMatch>> myMatches(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return const [];
  return ref.watch(matchingRepositoryProvider).fetchMatches();
}
