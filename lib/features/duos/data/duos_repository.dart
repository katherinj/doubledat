import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../../auth/data/auth_repository.dart';
import '../../profile/domain/profile.dart';
import '../domain/duo.dart';

part 'duos_repository.g.dart';

abstract interface class DuosRepository {
  /// My live (not dissolved) duos, oldest first, each with my friend's profile.
  Future<List<MyDuo>> fetchMyDuos();

  /// A one-time invite code for a friend (`create_invite`).
  Future<DuoInvite> createInvite();

  /// The duo an invite created, once the friend has accepted it; null while unused.
  Future<String?> fetchInviteDuoId(String inviteId);

  /// Joins a friend's duo with their code (`accept_invite`). Returns the pending duo's id.
  Future<String> acceptInvite(String code);

  /// Names a pending duo and picks its color (`create_duo`). Unlocks the color for both.
  Future<Duo> createDuo({required String duoId, required String? name, required String color});

  /// Every color I have unlocked.
  Future<List<UnlockedColor>> fetchUnlockedColors();

  /// Sets my app background to white or an unlocked color (`set_background`).
  Future<void> setBackground(String color);
}

class SupabaseDuosRepository implements DuosRepository {
  SupabaseDuosRepository(this._client);

  final SupabaseClient _client;

  String get _myId => _client.auth.currentUser?.id ?? (throw const NotSignedInFailure());

  @override
  Future<List<MyDuo>> fetchMyDuos() => _guard(() async {
    final myId = _myId;
    // Filter on membership: RLS also lets match members read each other's duos.
    final rows = await _client
        .from('duos')
        .select()
        .or('member_a.eq.$myId,member_b.eq.$myId')
        .neq('status', DuoStatus.dissolved.name)
        .order('created_at');
    final duos = rows.map(Duo.fromJson).toList();
    final partnerIds = duos.map((d) => d.memberA == myId ? d.memberB : d.memberA).toSet().toList();
    final partners = partnerIds.isEmpty
        ? <Profile>[]
        : (await _client.from('profiles').select(sharedProfileColumns).inFilter('id', partnerIds))
              .map(Profile.fromJson)
              .toList();
    final byId = {for (final p in partners) p.id: p};
    return [
      for (final duo in duos)
        MyDuo(duo: duo, myId: myId, partner: byId[duo.memberA == myId ? duo.memberB : duo.memberA]),
    ];
  });

  @override
  Future<DuoInvite> createInvite() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('create_invite');
    return DuoInvite.fromJson(Map<String, Object?>.from(rows.first as Map));
  });

  @override
  Future<String?> fetchInviteDuoId(String inviteId) => _guard(() async {
    final row = await _client.from('duo_invites').select('duo_id').eq('id', inviteId).maybeSingle();
    return row?['duo_id'] as String?;
  });

  @override
  Future<String> acceptInvite(String code) => _guard(() async {
    // Null means the code matches no invite (accept_invite returns it so wrong guesses still count).
    final duoId = await _client.rpc<String?>('accept_invite', params: {'p_code': code});
    return duoId ?? (throw const DuoFailure(DuoProblem.inviteInvalid));
  });

  @override
  Future<Duo> createDuo({required String duoId, required String? name, required String color}) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'create_duo',
      params: {'p_duo_id': duoId, 'p_name': name, 'p_color': color},
    );
    return Duo.fromJson(row);
  });

  @override
  Future<List<UnlockedColor>> fetchUnlockedColors() => _guard(() async {
    final rows = await _client.from('unlocked_colors').select('color, source_duo').order('unlocked_at');
    return rows.map(UnlockedColor.fromJson).toList();
  });

  @override
  Future<void> setBackground(String color) =>
      _guard(() => _client.rpc<void>('set_background', params: {'p_color': color}));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapDuoException(e);
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

/// Converts a duo RPC error into a typed failure. The messages are the guard messages raised in
/// supabase/migrations/20261213010000_duos_invites_colors.sql and 20261221000000_xo_invite_codes.sql.
Failure mapDuoException(PostgrestException e) => switch ((e.code, e.message)) {
  ('42501', 'duo not found') => const DuoFailure(DuoProblem.notFound),
  ('42501', 'only the person who sent the invite can set up the duo') => const DuoFailure(
    DuoProblem.onlyInviterCanSetUp,
  ),
  ('42501', _) => const NotSignedInFailure(),
  ('22023', 'you already have 3 duos') => const DuoFailure(DuoProblem.youHaveThreeDuos),
  ('22023', 'your friend already has 3 duos') => const DuoFailure(DuoProblem.friendHasThreeDuos),
  ('22023', 'you have too many open invites') => const DuoFailure(DuoProblem.tooManyOpenInvites),
  ('22023', 'daily invite limit reached') => const DuoFailure(DuoProblem.dailyInviteLimit),
  ('22023', 'invite code is invalid') => const DuoFailure(DuoProblem.inviteInvalid),
  ('54000', _) => const DuoFailure(DuoProblem.tooManyCodeTries),
  ('22023', 'invite has already been used') => const DuoFailure(DuoProblem.inviteUsed),
  ('22023', 'invite has expired') => const DuoFailure(DuoProblem.inviteExpired),
  ('22023', "you can't accept your own invite") => const DuoFailure(DuoProblem.ownInvite),
  ('22023', 'you two are already a duo') => const DuoFailure(DuoProblem.alreadyADuo),
  ('22023', 'duo is already set up') => const DuoFailure(DuoProblem.alreadySetUp),
  ('22023', 'duo name must be 40 characters or fewer') => const DuoFailure(DuoProblem.nameTooLong),
  ('22023', "duo name has a word that isn't allowed") => const DuoFailure(DuoProblem.nameNotAllowed),
  ('22023', 'one of you already has a duo in this color') => const DuoFailure(DuoProblem.colorTaken),
  ('22023', "that color isn't unlocked yet") => const DuoFailure(DuoProblem.colorLocked),
  _ => unexpected(e),
};

@Riverpod(keepAlive: true)
DuosRepository duosRepository(Ref ref) => SupabaseDuosRepository(Supabase.instance.client);

/// My live duos; empty when signed out.
@riverpod
Future<List<MyDuo>> myDuos(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return const [];
  return ref.watch(duosRepositoryProvider).fetchMyDuos();
}

/// Colors I have unlocked; empty when signed out.
@riverpod
Future<List<UnlockedColor>> unlockedColors(Ref ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId == null) return const [];
  return ref.watch(duosRepositoryProvider).fetchUnlockedColors();
}
