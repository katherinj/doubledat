import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:double_dat/features/attestation/data/attestation_repository.dart';
import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/links/link_opener.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/features/account/data/account_repository.dart';
import 'package:double_dat/features/account/domain/deletion_reason.dart';
import 'package:double_dat/features/account/data/export_sharer.dart';
import 'package:double_dat/features/auth/data/auth_repository.dart';
import 'package:double_dat/features/chat/data/chat_repository.dart';
import 'package:double_dat/features/chat/domain/chat.dart';
import 'package:double_dat/features/duos/data/duos_repository.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/location/data/city_lookup.dart';
import 'package:double_dat/features/location/data/device_location.dart';
import 'package:double_dat/features/location/data/discovery_settings_repository.dart';
import 'package:double_dat/features/location/domain/discovery_settings.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
import 'package:double_dat/features/matching/domain/matching.dart';
import 'package:double_dat/features/notifications/data/notifications_repository.dart';
import 'package:double_dat/features/notifications/domain/app_notification.dart';
import 'package:double_dat/features/photos/data/photo_picker.dart';
import 'package:double_dat/features/photos/data/photos_repository.dart';
import 'package:double_dat/features/photos/domain/photo.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:double_dat/features/profile/domain/profile_answers.dart';
import 'package:double_dat/features/safety/data/safety_repository.dart';
import 'package:double_dat/features/safety/domain/safety.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

/// In-memory auth. Tests set [nextFailure] to make the next call fail.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({String? signedInAs}) : _userId = signedInAs;

  final _changes = StreamController<String?>.broadcast();
  String? _userId;
  Failure? nextFailure;
  final sentCodesTo = <String>[];

  /// The addresses in [sentCodesTo] that may not become new accounts.
  final codesForExistingOnly = <String>[];

  /// The account's password; setting one means it no longer needs one.
  String? password;

  @override
  bool needsPassword = false;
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
  Future<void> sendCode(String email, {bool createAccount = true}) async {
    _failIfSet();
    if (!createAccount) codesForExistingOnly.add(email);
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
  Future<void> signIn({required String email, required String password}) async {
    _failIfSet();
    if (password != this.password) throw const WrongPasswordFailure();
    _userId = userIdForEmail;
    _changes.add(_userId);
  }

  @override
  Future<void> setPassword(String password) async {
    _failIfSet();
    this.password = password;
    needsPassword = false;
  }

  @override
  Future<void> signOut() async {
    _failIfSet();
    _userId = null;
    _changes.add(null);
  }
}

/// Records each device check; [failure] makes the next ones fail.
class FakeAttestationRepository implements AttestationRepository {
  Failure? failure;
  var calls = 0;

  @override
  Future<void> attest() async {
    calls++;
    final f = failure;
    if (f != null) throw f;
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profile});

  Profile? profile;
  Failure? fetchFailure;
  Failure? saveFailure;

  /// What setup saved, and what Edit profile saved.
  final saved = <ProfileAnswers>[];
  final edits = <ProfileAnswers>[];

  /// When set, saving waits for it, so tests can see the loading state.
  Completer<void>? saveGate;

  @override
  Future<Profile?> fetchMyProfile() async {
    final failure = fetchFailure;
    if (failure != null) throw failure;
    return profile;
  }

  @override
  Future<Profile> setUpProfile(ProfileAnswers answers) => _save(answers, saved);

  @override
  Future<Profile> editProfile(ProfileAnswers answers) => _save(answers, edits);

  Future<Profile> _save(ProfileAnswers answers, List<ProfileAnswers> into) async {
    await saveGate?.future;
    final failure = saveFailure;
    if (failure != null) throw failure;
    into.add(answers);
    final bio = answers.bio.trim();
    final result = Profile(
      id: profile?.id ?? FakeAuthRepository.userIdForEmail,
      firstName: answers.firstName.trim(),
      pronouns: answers.pronouns,
      genderIdentity: answers.genderIdentity,
      showGender: answers.showGender,
      interestedIn: answers.interestedIn,
      ageMin: answers.ageMin,
      ageMax: answers.ageMax,
      bio: bio.isEmpty ? null : bio,
      city: answers.city,
      heightCm: answers.heightCm,
      interests: answers.interests,
      prompts: answers.prompts,
      backgroundColor: profile?.backgroundColor ?? 'white',
    );
    profile = result;
    return result;
  }
}

/// In-memory duos. [profiles] is updated by [setBackground] the way `set_background` updates the row.
class FakeDuosRepository implements DuosRepository {
  FakeDuosRepository({this.myId = FakeAuthRepository.userIdForEmail, this.profiles, List<MyDuo>? duos})
    : duos = duos ?? [];

  final String myId;
  final FakeProfileRepository? profiles;
  List<MyDuo> duos;
  final unlocked = <UnlockedColor>[];

  /// Invite id -> the duo a friend created by joining; absent until they join.
  final joinedInvites = <String, String>{};
  Failure? nextFailure;
  Failure? fetchFailure;

  /// When set, fetchMyDuos waits for it, so tests can see the loading state.
  Completer<void>? fetchGate;

  /// Expiry given to new invites; tests move it into the past to see the expired state.
  DateTime inviteExpiresAt = DateTime.now().add(const Duration(days: 7));
  int invitesCreated = 0;
  final acceptedCodes = <String>[];
  final backgrounds = <String>[];

  /// Who joins when someone accepts my code in a test.
  static const friend = Profile(id: 'friend-1', firstName: 'Maya', pronouns: ['she/her']);

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  /// Simulates the friend accepting invite [inviteId]: a pending duo I invited them to.
  MyDuo friendJoins(String inviteId, {Profile partner = friend}) {
    final duo = MyDuo(
      myId: myId,
      partner: partner,
      duo: Duo(id: 'duo-$inviteId', memberA: myId, memberB: partner.id, invitedBy: myId, status: DuoStatus.pending),
    );
    duos = [...duos, duo];
    joinedInvites[inviteId] = duo.duo.id;
    return duo;
  }

  @override
  Future<List<MyDuo>> fetchMyDuos() async {
    await fetchGate?.future;
    final failure = fetchFailure;
    if (failure != null) throw failure;
    return List.of(duos);
  }

  @override
  Future<DuoInvite> createInvite() async {
    _failIfSet();
    invitesCreated++;
    return DuoInvite(inviteId: 'invite-$invitesCreated', code: 'XO48291$invitesCreated', expiresAt: inviteExpiresAt);
  }

  @override
  Future<String?> fetchInviteDuoId(String inviteId) async {
    _failIfSet();
    return joinedInvites[inviteId];
  }

  @override
  Future<String> acceptInvite(String code) async {
    _failIfSet();
    acceptedCodes.add(code);
    final duo = MyDuo(
      myId: myId,
      partner: friend,
      duo: Duo(id: 'duo-joined', memberA: myId, memberB: friend.id, invitedBy: friend.id, status: DuoStatus.pending),
    );
    duos = [...duos, duo];
    return duo.duo.id;
  }

  @override
  Future<Duo> createDuo({required String duoId, required String? name, required String color}) async {
    _failIfSet();
    final index = duos.indexWhere((d) => d.duo.id == duoId);
    final updated = duos[index].duo.copyWith(name: name, color: color, status: DuoStatus.active);
    duos = [...duos]..[index] = duos[index].copyWith(duo: updated);
    unlocked.add(UnlockedColor(color: color, sourceDuo: duoId));
    return updated;
  }

  @override
  Future<List<UnlockedColor>> fetchUnlockedColors() async => List.of(unlocked);

  @override
  Future<void> setBackground(String color) async {
    _failIfSet();
    backgrounds.add(color);
    final profile = profiles?.profile;
    if (profile != null) profiles?.profile = profile.copyWith(backgroundColor: color);
  }
}

class FakeMatchingRepository implements MatchingRepository {
  FakeMatchingRepository({Map<String, List<DiscoverDuo>>? cards, List<DuoLike>? likes, List<DuoMatch>? matches})
    : cards = cards ?? {},
      likes = likes ?? [],
      matches = matches ?? [];

  /// Discover cards per my duo id.
  final Map<String, List<DiscoverDuo>> cards;
  final List<DuoLike> likes;
  final List<DuoMatch> matches;

  /// Thrown by the next discover / fetch call.
  Failure? discoverFailure;
  Failure? fetchFailure;

  /// Thrown once by the next like, pass, veto or approve.
  Failure? nextFailure;

  /// Added to [matches] (and returned) when a like is approved.
  DuoMatch? matchOnApprove;

  final liked = <({String from, String to})>[];
  final passed = <({String from, String to})>[];
  final vetoed = <String>[];
  final approved = <String>[];

  void _throwNext() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<List<DiscoverDuo>> discover(String myDuoId) async {
    if (discoverFailure case final failure?) throw failure;
    return List.of(cards[myDuoId] ?? const []);
  }

  @override
  Future<void> like({required String fromDuo, required String toDuo}) async {
    _throwNext();
    liked.add((from: fromDuo, to: toDuo));
    cards[fromDuo]?.removeWhere((c) => c.duoId == toDuo);
  }

  @override
  Future<void> pass({required String fromDuo, required String toDuo}) async {
    _throwNext();
    passed.add((from: fromDuo, to: toDuo));
    cards[fromDuo]?.removeWhere((c) => c.duoId == toDuo);
  }

  @override
  Future<List<DuoLike>> fetchMyLikes() async {
    if (fetchFailure case final failure?) throw failure;
    return List.of(likes);
  }

  @override
  Future<void> veto(String likeId) async {
    _throwNext();
    vetoed.add(likeId);
    likes.removeWhere((l) => l.likeId == likeId);
  }

  @override
  Future<String?> approve(String likeId) async {
    _throwNext();
    approved.add(likeId);
    likes.removeWhere((l) => l.likeId == likeId);
    final match = matchOnApprove;
    if (match == null) return null;
    matches.insert(0, match);
    return match.id;
  }

  @override
  Future<List<DuoMatch>> fetchMatches() async {
    if (fetchFailure case final failure?) throw failure;
    return List.of(matches);
  }
}

/// The server's copy of my location and distance. Starts with a location, so Discover opens straight away.
class FakeDiscoverySettingsRepository implements DiscoverySettingsRepository {
  FakeDiscoverySettingsRepository({this.settings = const DiscoverySettings(hasLocation: true)});

  DiscoverySettings settings;

  /// Thrown by every fetch while set.
  Failure? fetchFailure;

  /// Thrown once by the next change.
  Failure? nextFailure;

  /// Set when the last change was under 15 minutes ago.
  bool tooSoon = false;

  final updates = <Coordinates>[];

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<DiscoverySettings> fetch() async {
    if (fetchFailure case final failure?) throw failure;
    return settings;
  }

  @override
  Future<bool> updateLocation(Coordinates coordinates) async {
    _failIfSet();
    if (tooSoon) return false;
    updates.add(coordinates);
    settings = settings.copyWith(hasLocation: true);
    return true;
  }

  @override
  Future<void> clearLocation() async {
    _failIfSet();
    settings = settings.copyWith(hasLocation: false);
  }

  @override
  Future<void> setMaxDistance(int miles) async {
    _failIfSet();
    settings = settings.copyWith(maxDistanceMiles: miles);
  }
}

/// A phone that is always in Austin. [answer] is what the person picks in the system prompt.
class FakeDeviceLocation implements DeviceLocation {
  FakeDeviceLocation({this.state = LocationAccess.allowed, this.answer = LocationAccess.allowed});

  LocationAccess state;
  LocationAccess answer;

  /// Thrown by every reading while set.
  Failure? readFailure;

  int asked = 0;
  final openedSettings = <LocationAccess>[];

  @override
  Future<LocationAccess> access() async => state;

  @override
  Future<LocationAccess> ask() async {
    asked++;
    return state = answer;
  }

  @override
  Future<Coordinates> current({required Duration timeLimit}) async {
    if (readFailure case final failure?) throw failure;
    return (latitude: 30.267153, longitude: -97.743057);
  }

  @override
  Future<void> openSettings(LocationAccess access) async => openedSettings.add(access);
}

/// Knows one city, wherever it's asked about.
class FakeCityLookup implements CityLookup {
  static const place = (name: 'Austin, TX', coordinates: (latitude: 30.267, longitude: -97.743));

  /// Thrown by every lookup while set.
  Failure? failure;

  final searched = <String>[];

  @override
  Future<CityPlace> find(String city) async {
    searched.add(city);
    if (failure case final failure?) throw failure;
    return place;
  }

  @override
  Future<String> nameAt(Coordinates coordinates) async {
    if (failure case final failure?) throw failure;
    return place.name;
  }
}

/// In-memory group chats. [receive] delivers a message as Realtime would.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository({Map<String, List<ChatMessage>>? messages, List<ChatSummary>? chats, this.myId = 'user-1'})
    : messages = messages ?? {},
      chats = chats ?? [];

  final Map<String, List<ChatMessage>> messages;
  final List<ChatSummary> chats;
  final String myId;

  /// Thrown by every fetch while set.
  Failure? fetchFailure;

  /// Thrown once by the next send.
  Failure? nextSendFailure;

  final sent = <({String matchId, String body})>[];
  final readUpTo = <String, int>{};
  final _live = <String, StreamController<ChatMessage>>{};
  var _nextId = 1000;

  /// Someone in the chat sent [message].
  void receive(ChatMessage message) {
    (messages[message.matchId] ??= []).add(message);
    _live[message.matchId]?.add(message);
  }

  @override
  Future<List<ChatMessage>> fetchPage(String matchId, {int? beforeId}) async {
    if (fetchFailure case final failure?) throw failure;
    final all = [...?messages[matchId]]..sort((a, b) => a.id.compareTo(b.id));
    final older = beforeId == null ? all : all.where((m) => m.id < beforeId).toList();
    return older.length <= chatPageSize ? older : older.sublist(older.length - chatPageSize);
  }

  @override
  Stream<ChatMessage> newMessages(String matchId) =>
      (_live[matchId] ??= StreamController<ChatMessage>.broadcast()).stream;

  @override
  Future<ChatMessage> send(String matchId, String body) async {
    final failure = nextSendFailure;
    nextSendFailure = null;
    if (failure != null) throw failure;
    sent.add((matchId: matchId, body: body));
    final message = ChatMessage(id: _nextId++, matchId: matchId, senderId: myId, body: body, createdAt: DateTime.now());
    // Realtime echoes my own message too; the screen must not show it twice.
    receive(message);
    return message;
  }

  @override
  Future<void> markRead(String matchId, int messageId) async => readUpTo[matchId] = messageId;

  @override
  Future<List<ChatSummary>> fetchChats() async {
    if (fetchFailure case final failure?) throw failure;
    return List.of(chats);
  }
}

/// In-memory reports, unmatches and leaving. When given the other fakes, it changes them the way the server
/// would: an unmatch or a block removes the match, leaving removes the duo.
class FakeSafetyRepository implements SafetyRepository {
  FakeSafetyRepository({this.matching, this.duos});

  final FakeMatchingRepository? matching;
  final FakeDuosRepository? duos;

  final reports = <({ReportTarget target, ReportReason reason, bool block})>[];
  final unmatched = <String>[];
  final left = <String>[];

  /// Thrown once by the next call.
  Failure? nextFailure;

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<void> report(ReportTarget target, ReportReason reason, {String? details, bool block = false}) async {
    _failIfSet();
    reports.add((target: target, reason: reason, block: block));
    if (target case DuoReport(:final duoId) when block) matching?.matches.removeWhere((m) => m.theirDuo.id == duoId);
  }

  @override
  Future<void> unmatch(String matchId) async {
    _failIfSet();
    unmatched.add(matchId);
    matching?.matches.removeWhere((m) => m.id == matchId);
  }

  @override
  Future<void> leaveDuo(String duoId) async {
    _failIfSet();
    left.add(duoId);
    duos?.duos = [
      for (final d in duos?.duos ?? const <MyDuo>[])
        if (d.duo.id != duoId) d,
    ];
    matching?.matches.removeWhere((m) => m.myDuo.duo.id == duoId);
  }
}

class FakeAccountRepository implements AccountRepository {
  Failure? nextFailure;
  int deletions = 0;
  (DeletionReason?, String)? feedback;
  int exports = 0;
  String exportJson = '{"format_version": 1}';

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  @override
  Future<void> deleteAccount({DeletionReason? reason, String comment = ''}) async {
    _failIfSet();
    feedback = (reason, comment);
    deletions++;
  }

  @override
  Future<String> exportData() async {
    _failIfSet();
    exports++;
    return exportJson;
  }
}

class FakeExportSharer implements ExportSharer {
  final shared = <String>[];

  @override
  Future<void> share(String json, {required DateTime now, Rect? origin}) async => shared.add(json);
}

/// In-memory photos. [mainPaths] is what other people's main photos resolve to; my own photos live in [photos].
class FakePhotosRepository implements PhotosRepository {
  FakePhotosRepository({List<Photo>? photos, Map<String, String>? mainPaths})
    : photos = photos ?? [],
      mainPaths = mainPaths ?? {};

  final List<Photo> photos;
  final Map<String, String> mainPaths;
  final uploads = <Uint8List>[];
  final deletedFiles = <String>[];
  Failure? nextFailure;
  int folderWipes = 0;
  var _next = 0;

  void _failIfSet() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
  }

  void _renumber() {
    for (final (i, photo) in photos.indexed) {
      photos[i] = photo.copyWith(position: i + 1);
    }
  }

  @override
  Future<List<Photo>> myPhotos() async {
    _failIfSet();
    return List.of(photos);
  }

  @override
  Future<void> addPhoto(Uint8List jpeg) async {
    _failIfSet();
    if (photos.length >= maxPhotos) throw const PhotoFailure(PhotoProblem.tooMany);
    uploads.add(jpeg);
    _next++;
    photos.add(
      Photo(id: 'photo-$_next', path: 'me/photo-$_next.jpg', position: photos.length + 1, status: PhotoStatus.pending),
    );
  }

  @override
  Future<void> removePhoto(Photo photo) async {
    _failIfSet();
    photos.removeWhere((p) => p.id == photo.id);
    deletedFiles.add(photo.path);
    _renumber();
  }

  @override
  Future<void> reorder(List<String> photoIds) async {
    _failIfSet();
    photos.sort((a, b) => photoIds.indexOf(a.id).compareTo(photoIds.indexOf(b.id)));
    _renumber();
  }

  @override
  Future<String?> mainPhotoPath(String userId) async => mainPaths[userId];

  @override
  Future<String> signedUrl(String path) async => 'https://photos.test/$path';

  @override
  Future<void> deleteAllMyFiles() async {
    _failIfSet();
    folderWipes++;
  }
}

/// Hands back [next] (null = the person cancelled) or throws [nextFailure].
class FakePhotoPicker implements PhotoPicker {
  Uint8List? next = Uint8List.fromList([0xFF, 0xD8, 0xFF]);
  Failure? nextFailure;
  final sources = <PhotoPickSource>[];

  @override
  Future<Uint8List?> pick(PhotoPickSource source) async {
    sources.add(source);
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    return next;
  }
}

/// In-memory notifications, newest first as the server returns them.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({List<AppNotification>? items}) : items = items ?? [];

  final List<AppNotification> items;
  Failure? nextFailure;
  int fetches = 0;
  final markReadCalls = <List<String>?>[];

  @override
  Future<List<AppNotification>> fetch() async {
    fetches++;
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw failure;
    return [
      for (final n in items)
        if (n.kind != NotificationKind.message) n,
    ];
  }

  @override
  Future<void> markRead({List<String>? ids}) async {
    markReadCalls.add(ids);
    final now = DateTime.utc(2026, 12, 14, 18);
    for (final (i, n) in items.indexed) {
      if (ids == null || ids.contains(n.id)) items[i] = n.copyWith(readAt: n.readAt ?? now);
    }
  }
}

/// Records analytics events instead of sending them.
class FakeAnalytics implements Analytics {
  final events = <AnalyticsEvent>[];

  @override
  void track(AnalyticsEvent event) => events.add(event);
}

/// The analytics events the app under test has sent so far.
List<AnalyticsEvent> trackedEvents(WidgetTester tester) {
  final analytics = ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first)).read(analyticsProvider);
  return analytics is FakeAnalytics ? analytics.events : throw StateError('analytics is not faked');
}

/// Records the pages opened instead of leaving the app. Set [opens] to false to act as if none could be.
class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.opens = true});

  final bool opens;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return opens;
  }
}
