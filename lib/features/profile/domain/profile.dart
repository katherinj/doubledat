import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// A row of `public.profiles`. Birthdate, orientation and location live in the private
/// schema and are never part of this model.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String firstName,
    @Default(<String>[]) List<String> pronouns,
    @Default(<String>[]) List<String> genderIdentity,
    @Default(<String>[]) List<String> interestedIn,
    @Default(18) int ageMin,
    @Default(99) int ageMax,
    String? bio,
    String? city,
    @Default('white') String backgroundColor,
    @Default(false) bool showOrientation,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) => _$ProfileFromJson(json);
}

/// What the profile setup screen sends to `complete_profile`.
@freezed
abstract class ProfileDraft with _$ProfileDraft {
  const factory ProfileDraft({
    required String firstName,
    required DateTime birthdate,
    required List<String> pronouns,
    required List<String> genderIdentity,
    required List<String> interestedIn,
    required int ageMin,
    required int ageMax,
    String? bio,
  }) = _ProfileDraft;
}

/// What the edit profile screen sends to `update_profile`. No birthdate: it can't be changed once set.
@freezed
abstract class ProfileEdit with _$ProfileEdit {
  const factory ProfileEdit({
    required String firstName,
    required List<String> pronouns,
    required List<String> genderIdentity,
    required List<String> interestedIn,
    required int ageMin,
    required int ageMax,
    String? bio,
  }) = _ProfileEdit;
}

/// Values stored in `gender_identity` and `interested_in` for the preset chips.
/// Self-described identities are stored as typed.
abstract final class GenderKeys {
  static const woman = 'woman';
  static const man = 'man';
  static const nonbinary = 'nonbinary';
  static const all = [woman, man, nonbinary];
}
