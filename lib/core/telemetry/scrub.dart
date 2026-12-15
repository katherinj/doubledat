import 'package:sentry_flutter/sentry_flutter.dart';

/// Removes personal data from crash reports before they leave the device (CLAUDE.md: never send orientation,
/// exact location or message bodies to crash reports). Pure functions, so they can be tested directly.

final _jwt = RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]+');
final _url = RegExp(r'https?://\S+');
final _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');
final _uuid = RegExp(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}');
final _longNumber = RegExp(r'\d{6,}');

/// The longest error text kept, after scrubbing.
const maxScrubbedLength = 300;

/// Exceptions from Supabase carry server text (row values, guard messages, request URLs): only their type is
/// kept, never their message.
const serverExceptionTypes = {
  'PostgrestException',
  'AuthException',
  'AuthApiException',
  'AuthRetryableFetchException',
  'AuthSessionMissingException',
  'StorageException',
  'FunctionException',
  'RealtimeSubscribeException',
  'ClientException',
};

/// Replaces tokens, links, emails, ids and long numbers (sign-in codes, phone numbers) in [text].
String scrubText(String text) {
  final scrubbed = text
      .replaceAll(_jwt, '<token>')
      .replaceAll(_url, '<url>')
      .replaceAll(_email, '<email>')
      .replaceAll(_uuid, '<id>')
      .replaceAll(_longNumber, '<number>');
  return scrubbed.length <= maxScrubbedLength ? scrubbed : '${scrubbed.substring(0, maxScrubbedLength)}…';
}

/// Strips an outgoing crash report down to what is needed to fix the bug: error types, scrubbed messages,
/// stack traces, app and OS versions. No user, request, breadcrumbs, server name or device name.
SentryEvent scrubEvent(SentryEvent event) {
  event
    ..user = null
    ..request = null
    ..serverName = null
    ..breadcrumbs = null
    ..transaction = null;
  event.contexts.device?.name = null;
  final message = event.message;
  if (message != null) {
    event.message = SentryMessage(scrubText(message.formatted));
  }
  for (final exception in event.exceptions ?? const <SentryException>[]) {
    final value = exception.value;
    if (value == null) continue;
    exception.value = serverExceptionTypes.contains(exception.type) ? null : scrubText(value);
  }
  return event;
}
