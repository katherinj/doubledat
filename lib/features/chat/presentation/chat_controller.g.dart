// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
/// counts as read.

@ProviderFor(ChatThread)
final chatThreadProvider = ChatThreadFamily._();

/// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
/// counts as read.
final class ChatThreadProvider extends $AsyncNotifierProvider<ChatThread, ChatThreadState> {
  /// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
  /// counts as read.
  ChatThreadProvider._({required ChatThreadFamily super.from, required String super.argument})
    : super(
        retry: null,
        name: r'chatThreadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatThreadHash();

  @override
  String toString() {
    return r'chatThreadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ChatThread create() => ChatThread();

  @override
  bool operator ==(Object other) {
    return other is ChatThreadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$chatThreadHash() => r'a6d4524a33584b7dd3351d2967a2e7c86331d80c';

/// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
/// counts as read.

final class ChatThreadFamily extends $Family
    with
        $ClassFamilyOverride<
          ChatThread,
          AsyncValue<ChatThreadState>,
          ChatThreadState,
          FutureOr<ChatThreadState>,
          String
        > {
  ChatThreadFamily._()
    : super(
        retry: null,
        name: r'chatThreadProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
  /// counts as read.

  ChatThreadProvider call(String matchId) => ChatThreadProvider._(argument: matchId, from: this);

  @override
  String toString() => r'chatThreadProvider';
}

/// One open chat. Lives while the chat screen is open: it listens for new messages, and everything it shows
/// counts as read.

abstract class _$ChatThread extends $AsyncNotifier<ChatThreadState> {
  late final _$args = ref.$arg as String;
  String get matchId => _$args;

  FutureOr<ChatThreadState> build(String matchId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ChatThreadState>, ChatThreadState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ChatThreadState>, ChatThreadState>,
              AsyncValue<ChatThreadState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
