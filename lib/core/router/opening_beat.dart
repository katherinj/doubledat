import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'opening_beat.g.dart';

/// Whether the splash heart has finished its first beat since the app opened. The router waits for it, so a fast
/// start doesn't cut the beat short. Later visits to the splash don't wait.
@Riverpod(keepAlive: true)
class OpeningBeat extends _$OpeningBeat {
  @override
  bool build() => false;

  void finish() => state = true;
}
