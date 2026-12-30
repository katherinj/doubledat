// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'email_code_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EmailCodeController)
final emailCodeControllerProvider = EmailCodeControllerFamily._();

final class EmailCodeControllerProvider extends $NotifierProvider<EmailCodeController, EmailCodeState> {
  EmailCodeControllerProvider._({
    required EmailCodeControllerFamily super.from,
    required EmailCodePurpose super.argument,
  }) : super(
         retry: null,
         name: r'emailCodeControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$emailCodeControllerHash();

  @override
  String toString() {
    return r'emailCodeControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EmailCodeController create() => EmailCodeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EmailCodeState value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<EmailCodeState>(value));
  }

  @override
  bool operator ==(Object other) {
    return other is EmailCodeControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$emailCodeControllerHash() => r'3d26e3f80398cccced4b2a56fda0bfbdae933b19';

final class EmailCodeControllerFamily extends $Family
    with $ClassFamilyOverride<EmailCodeController, EmailCodeState, EmailCodeState, EmailCodeState, EmailCodePurpose> {
  EmailCodeControllerFamily._()
    : super(
        retry: null,
        name: r'emailCodeControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EmailCodeControllerProvider call(EmailCodePurpose purpose) =>
      EmailCodeControllerProvider._(argument: purpose, from: this);

  @override
  String toString() => r'emailCodeControllerProvider';
}

abstract class _$EmailCodeController extends $Notifier<EmailCodeState> {
  late final _$args = ref.$arg as EmailCodePurpose;
  EmailCodePurpose get purpose => _$args;

  EmailCodeState build(EmailCodePurpose purpose);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EmailCodeState, EmailCodeState>;
    final element =
        ref.element
            as $ClassProviderElement<AnyNotifier<EmailCodeState, EmailCodeState>, EmailCodeState, Object?, Object?>;
    return element.handleCreate(ref, () => build(_$args));
  }
}
