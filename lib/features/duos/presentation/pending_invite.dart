import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pending_invite.g.dart';

/// A friend's invite code entered before signing up. Kept in memory only: it is used as soon
/// as the profile exists, then cleared.
@Riverpod(keepAlive: true)
class PendingInviteCode extends _$PendingInviteCode {
  @override
  String? build() => null;

  void save(String code) => state = code;

  void clear() => state = null;
}
