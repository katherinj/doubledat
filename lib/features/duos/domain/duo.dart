import 'package:freezed_annotation/freezed_annotation.dart';

import '../../profile/domain/profile.dart';

part 'duo.freezed.dart';
part 'duo.g.dart';

/// Matches `public.duo_status`.
enum DuoStatus { pending, active, paused, dissolved }

/// A row of `public.duos`.
@freezed
abstract class Duo with _$Duo {
  const factory Duo({
    required String id,
    required String memberA,
    required String memberB,
    required String invitedBy,
    String? name,
    String? color,
    required DuoStatus status,
    @Default(false) bool groupHangOk,
  }) = _Duo;

  factory Duo.fromJson(Map<String, Object?> json) => _$DuoFromJson(json);
}

/// One of my duos, with my friend's profile. [partner] is null if their account is gone.
@freezed
abstract class MyDuo with _$MyDuo {
  const MyDuo._();

  const factory MyDuo({required Duo duo, required String myId, Profile? partner}) = _MyDuo;

  String get partnerId => duo.memberA == myId ? duo.memberB : duo.memberA;

  bool get iInvited => duo.invitedBy == myId;

  bool get isPending => duo.status == DuoStatus.pending;

  /// The pending duo is waiting on me to name it and pick its color.
  bool get needsMySetUp => isPending && iInvited;
}

/// A fresh invite from `create_invite()`. The code is shown once; only its hash is stored.
@freezed
abstract class DuoInvite with _$DuoInvite {
  const factory DuoInvite({required String inviteId, required String code, required DateTime expiresAt}) = _DuoInvite;

  factory DuoInvite.fromJson(Map<String, Object?> json) => _$DuoInviteFromJson(json);
}

/// A row of `public.unlocked_colors`.
@freezed
abstract class UnlockedColor with _$UnlockedColor {
  const factory UnlockedColor({required String color, String? sourceDuo}) = _UnlockedColor;

  factory UnlockedColor.fromJson(Map<String, Object?> json) => _$UnlockedColorFromJson(json);
}

/// A person can be in at most this many live duos (DD-UXD-001 US-03).
const maxLiveDuos = 3;
