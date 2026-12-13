import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/matching/domain/matching.dart';
import 'package:double_dat/features/profile/domain/profile.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_routed.dart';

/// Kat's active pink duo with Maya.
final tacoTwins = MyDuo(
  myId: kat.id,
  partner: FakeDuosRepository.friend,
  duo: Duo(
    id: 'taco',
    memberA: kat.id,
    memberB: FakeDuosRepository.friend.id,
    invitedBy: kat.id,
    color: 'pink',
    status: DuoStatus.active,
  ),
);

/// Kat's active mint duo with Lou.
final brunchClub = MyDuo(
  myId: kat.id,
  partner: const Profile(id: 'lou', firstName: 'Lou'),
  duo: Duo(id: 'brunch', memberA: kat.id, memberB: 'lou', invitedBy: kat.id, color: 'mint', status: DuoStatus.active),
);

const jessAndPriya = DiscoverDuo(
  duoId: 'karaoke',
  color: 'blue',
  groupHangOk: true,
  distanceMiles: 2,
  members: [
    DuoMember(firstName: 'Jess', age: 27, pronouns: ['she/her'], bio: 'Karaoke regular'),
    DuoMember(firstName: 'Priya', age: 26, pronouns: ['she/they']),
  ],
);

const rioAndNoor = DiscoverDuo(
  duoId: 'sunday',
  duoName: 'Sunday Funday',
  color: 'mint',
  members: [
    DuoMember(firstName: 'Rio', age: 26),
    DuoMember(firstName: 'Noor', age: 25),
  ],
);

/// A like toward Jess & Priya from the Taco Twins, made by [likedBy], with [left] of the veto window to go.
DuoLike likeOfJessAndPriya({
  String likedBy = 'friend-1',
  Duration left = const Duration(hours: 22, minutes: 50),
  LikeStatus status = LikeStatus.pendingVeto,
  String id = 'like-1',
}) {
  final deadline = DateTime.now().add(left);
  return DuoLike(
    likeId: id,
    fromDuo: tacoTwins.duo.id,
    likedBy: likedBy,
    status: status,
    vetoDeadline: deadline,
    createdAt: deadline.subtract(const Duration(hours: 24)),
    toDuo: jessAndPriya.duoId,
    toDuoColor: 'blue',
    toDuoMembers: jessAndPriya.members,
  );
}

/// The Taco Twins (pink) matched with Jess & Priya (blue): Cotton candy.
DuoMatch tacoMatch({bool unlockedMixForMe = true, String theirColor = 'blue'}) => DuoMatch(
  id: 'match-1',
  myDuo: tacoTwins,
  theirDuo: Duo(
    id: 'karaoke',
    memberA: 'jess',
    memberB: 'priya',
    invitedBy: 'jess',
    color: theirColor,
    status: DuoStatus.active,
  ),
  theirMembers: const [
    Profile(id: 'jess', firstName: 'Jess'),
    Profile(id: 'priya', firstName: 'Priya'),
  ],
  mixColor: theirColor == 'pink' ? 'pink' : 'cotton_candy',
  createdAt: DateTime.now(),
  unlockedMixForMe: unlockedMixForMe,
);
