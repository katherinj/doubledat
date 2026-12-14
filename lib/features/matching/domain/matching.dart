import 'package:freezed_annotation/freezed_annotation.dart';

import '../../duos/domain/duo.dart';
import '../../profile/domain/profile.dart';

part 'matching.freezed.dart';
part 'matching.g.dart';

/// A person on another duo's card: only what `discover_duos` and `my_likes` return.
/// Never gender, orientation, birthdate or location.
@freezed
abstract class DuoMember with _$DuoMember {
  const factory DuoMember({
    required String firstName,

    /// Storage path of their main approved photo (Discover only).
    String? photo,
    int? age,
    @Default(<String>[]) List<String> pronouns,
    String? bio,
    String? city,
  }) = _DuoMember;

  factory DuoMember.fromJson(Map<String, Object?> json) => _$DuoMemberFromJson(json);
}

/// A card in Discover (a row of `discover_duos`).
@freezed
abstract class DiscoverDuo with _$DiscoverDuo {
  const factory DiscoverDuo({
    required String duoId,
    String? duoName,
    required String color,
    @Default(false) bool groupHangOk,
    int? distanceMiles,
    @Default(<DuoMember>[]) List<DuoMember> members,
  }) = _DiscoverDuo;

  factory DiscoverDuo.fromJson(Map<String, Object?> json) => _$DiscoverDuoFromJson(json);
}

/// Matches `public.like_status`; my_likes() returns only the two waiting states.
enum LikeStatus {
  @JsonValue('pending_veto')
  pendingVeto,
  active,
}

/// A like one of my duos made that is still waiting (a row of `my_likes`).
@freezed
abstract class DuoLike with _$DuoLike {
  const DuoLike._();

  const factory DuoLike({
    required String likeId,
    required String fromDuo,
    required String likedBy,
    required LikeStatus status,
    required DateTime vetoDeadline,
    required DateTime createdAt,
    required String toDuo,
    String? toDuoName,
    required String toDuoColor,
    @Default(<DuoMember>[]) List<DuoMember> toDuoMembers,
  }) = _DuoLike;

  factory DuoLike.fromJson(Map<String, Object?> json) => _$DuoLikeFromJson(json);

  /// My friend liked this and I can still veto or approve it.
  bool waitsForMe(String myId, DateTime now) =>
      status == LikeStatus.pendingVeto && likedBy != myId && vetoDeadline.isAfter(now);

  /// Whole hours left in the veto window, at least 1 while it is open.
  int hoursLeft(DateTime now) {
    final left = vetoDeadline.difference(now);
    if (left <= Duration.zero) return 0;
    return (left.inMinutes / 60).ceil().clamp(1, 24);
  }
}

/// An active match between one of my duos and another duo.
@freezed
abstract class DuoMatch with _$DuoMatch {
  const factory DuoMatch({
    required String id,
    required MyDuo myDuo,
    required Duo theirDuo,
    @Default(<Profile>[]) List<Profile> theirMembers,

    /// The chat color: the named mix, or the shared duo color when both duos chose the same one.
    required String mixColor,
    required DateTime createdAt,

    /// This match is what unlocked [mixColor] for me (false if I already had it, or for a same-color match).
    @Default(false) bool unlockedMixForMe,
  }) = _DuoMatch;
}
