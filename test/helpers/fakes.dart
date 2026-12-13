import 'dart:async';

import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/profile/domain/profile.dart';

/// In-memory auth. Tests set [nextFailure] to make the next call fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({String? signedInAs}) : _userId = signedInAs;

  final _changes = StreamController<String?>.broadcast();
  String? _userId;
  Failure? nextFailure;
  final sentCodesTo = <String>[];
  final verified = <({String email, String code})>[];

  /// The code verifyCode accepts.
  static const validCode = '123456';
  static const userIdForEmail = 'user-1';

  @override
  String? get currentUserId => _userId;

  @override
  Stream<String?> userIdChanges() => _changes.stream;

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<void> sendCode(String email) async {
    _failIfSet();
    sentCodesTo.add(email);
  }

  @override
  Future<void> verifyCode({required String email, required String code}) async {
    _failIfSet();
    verified.add((email: email, code: code));
    if (code != validCode) throw const InvalidCodeFailure();
    _userId = userIdForEmail;
    _changes.add(_userId);
  }

  @override
  Future<void> signOut() async {
    _failIfSet();
    _userId = null;
    _changes.add(null);
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profile});

  Profile? profile;
  Failure? fetchFailure;
  Failure? saveFailure;
  final saved = <ProfileDraft>[];

  /// When set, completeProfile waits for it, so tests can see the loading state.
  Completer<void>? saveGate;

  @override
  Future<Profile?> fetchMyProfile() async {
    final failure = fetchFailure;
    if (failure != null) throw failure;
    return profile;
  }

  @override
  Future<Profile> completeProfile(ProfileDraft draft) async {
    await saveGate?.future;
    final failure = saveFailure;
    if (failure != null) throw failure;
    saved.add(draft);
    final result = Profile(
      id: FakeAuthRepository.userIdForEmail,
      firstName: draft.firstName,
      pronouns: draft.pronouns,
      genderIdentity: draft.genderIdentity,
      interestedIn: draft.interestedIn,
      ageMin: draft.ageMin,
      ageMax: draft.ageMax,
    );
    profile = result;
    return result;
  }
}
