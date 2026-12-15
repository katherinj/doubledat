import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../duos/data/duos_repository.dart';
import '../../duos/domain/duo.dart';
import '../../profile/data/profile_repository.dart';
import '../data/push_registration.dart';

part 'push_setup.g.dart';

/// Keeps this device registered for pushes while someone with a profile is signed in. Asks for notification
/// permission once they have a live duo: that's when the first push ("Maya liked Jess & Priya") can arrive, and
/// iOS only lets an app ask once. Runs again whenever the profile or duos reload; repeat runs cost nothing.
@Riverpod(keepAlive: true)
Future<void> pushSetup(Ref ref) async {
  final profile = await ref.watch(myProfileProvider.future);
  if (profile == null) return;
  final duos = await ref.watch(myDuosProvider.future);
  final hasLiveDuo = duos.any((myDuo) => myDuo.duo.status == DuoStatus.active);
  await ref.read(pushRegistrationProvider).sync(askIfNotAsked: hasLiveDuo);
}
