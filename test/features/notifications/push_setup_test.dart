import 'package:double_dat/features/duos/data/duos_repository.dart';
import 'package:double_dat/features/duos/domain/duo.dart';
import 'package:double_dat/features/notifications/data/push_registration.dart';
import 'package:double_dat/features/notifications/presentation/push_setup.dart';
import 'package:double_dat/features/profile/data/profile_repository.dart';
import 'package:double_dat/features/profile/domain/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingPushRegistration implements PushRegistration {
  final syncs = <bool>[];

  @override
  Future<void> sync({required bool askIfNotAsked}) async => syncs.add(askIfNotAsked);

  @override
  Future<void> unregister() async {}
}

const me = Profile(id: 'me', firstName: 'Kat');

MyDuo duoWith(DuoStatus status) => MyDuo(
  myId: me.id,
  duo: Duo(id: 'duo-1', memberA: me.id, memberB: 'friend-1', invitedBy: me.id, status: status),
);

void main() {
  Future<List<bool>> run({required Profile? profile, List<MyDuo> duos = const []}) async {
    final push = RecordingPushRegistration();
    final container = ProviderContainer(
      overrides: [
        myProfileProvider.overrideWith((ref) async => profile),
        myDuosProvider.overrideWith((ref) async => duos),
        pushRegistrationProvider.overrideWithValue(push),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pushSetupProvider.future);
    return push.syncs;
  }

  test('signed out or before a profile exists, push is left alone', () async {
    expect(await run(profile: null), isEmpty);
  });

  test('with a profile but no duo yet, the device is synced without asking', () async {
    expect(await run(profile: me), [false]);
  });

  test('while the only duo waits for the friend, nobody is asked yet', () async {
    expect(await run(profile: me, duos: [duoWith(DuoStatus.pending)]), [false]);
  });

  test('once a duo is live, the person is asked for notifications', () async {
    expect(await run(profile: me, duos: [duoWith(DuoStatus.pending), duoWith(DuoStatus.active)]), [true]);
  });
}
