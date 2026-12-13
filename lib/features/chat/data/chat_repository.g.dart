// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(chatRepository)
final chatRepositoryProvider = ChatRepositoryProvider._();

final class ChatRepositoryProvider extends $FunctionalProvider<ChatRepository, ChatRepository, ChatRepository>
    with $Provider<ChatRepository> {
  ChatRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatRepositoryHash();

  @$internal
  @override
  $ProviderElement<ChatRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  ChatRepository create(Ref ref) {
    return chatRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChatRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<ChatRepository>(value));
  }
}

String _$chatRepositoryHash() => r'85b841f2f820128bfcb40c56e996edd4901fc367';

/// My active chats for the Inbox; empty when signed out.

@ProviderFor(myChats)
final myChatsProvider = MyChatsProvider._();

/// My active chats for the Inbox; empty when signed out.

final class MyChatsProvider
    extends $FunctionalProvider<AsyncValue<List<ChatSummary>>, List<ChatSummary>, FutureOr<List<ChatSummary>>>
    with $FutureModifier<List<ChatSummary>>, $FutureProvider<List<ChatSummary>> {
  /// My active chats for the Inbox; empty when signed out.
  MyChatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myChatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myChatsHash();

  @$internal
  @override
  $FutureProviderElement<List<ChatSummary>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ChatSummary>> create(Ref ref) {
    return myChats(ref);
  }
}

String _$myChatsHash() => r'd16416fd4630385b2e7ca1f97d66f939a0091d62';
