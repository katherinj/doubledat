import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/core/telemetry/analytics.dart';
import 'package:double_dat/core/telemetry/error_observer.dart';
import 'package:double_dat/core/telemetry/error_reporter.dart';
import 'package:double_dat/core/telemetry/scrub.dart';
import 'package:double_dat/features/matching/data/matching_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _broken = Provider<int>((ref) => throw StateError('bug'));
final _offline = Provider<int>((ref) => throw const NetworkFailure());

void main() {
  late List<Object> reported;

  setUp(() {
    reported = [];
    ErrorReporter.sink = (error, _) => reported.add(error);
  });

  tearDown(() => ErrorReporter.sink = (_, _) {});

  group('scrubText', () {
    test('removes emails, ids, tokens, links and long numbers', () {
      expect(
        scrubText(
          'kat@example.test a0000000-0000-0000-0000-000000000001 eyJhbGciOi.eyJzdWIi.c2lnbmF0dXJl '
          'https://x.supabase.co/rest/v1/profiles?id=eq.1 code 260214',
        ),
        '<email> <id> <token> <url> code <number>',
      );
    });

    test('keeps ordinary error text and cuts long text', () {
      expect(scrubText('RangeError: index 3 out of range'), 'RangeError: index 3 out of range');
      expect(scrubText('x' * 400).length, maxScrubbedLength + 1);
    });
  });

  group('scrubEvent', () {
    test('drops the user, request, breadcrumbs, server and device name', () {
      final event = SentryEvent(
        user: SentryUser(id: 'u1', email: 'kat@example.test'),
        request: SentryRequest(url: 'https://x.supabase.co'),
        serverName: 'kats-iphone',
        breadcrumbs: [Breadcrumb(message: 'GET /profiles')],
        transaction: '/chat/a0000000-0000-0000-0000-000000000001',
        contexts: Contexts(
          device: SentryDevice(name: "Kat's iPhone", model: 'iPhone17,1'),
        ),
      );
      final scrubbed = scrubEvent(event);
      expect(scrubbed.user, isNull);
      expect(scrubbed.request, isNull);
      expect(scrubbed.serverName, isNull);
      expect(scrubbed.breadcrumbs, isNull);
      expect(scrubbed.transaction, isNull);
      expect(scrubbed.contexts.device?.name, isNull);
      expect(scrubbed.contexts.device?.model, 'iPhone17,1');
    });

    test('keeps only the type of a Supabase error and scrubs other messages', () {
      final event = SentryEvent(
        message: SentryMessage('failed for kat@example.test'),
        exceptions: [
          SentryException(type: 'PostgrestException', value: 'Failing row contains (Kat, women)'),
          SentryException(type: 'StateError', value: 'no duo a0000000-0000-0000-0000-000000000001'),
        ],
      );
      final scrubbed = scrubEvent(event);
      expect(scrubbed.message?.formatted, 'failed for <email>');
      expect(scrubbed.exceptions?.first.type, 'PostgrestException');
      expect(scrubbed.exceptions?.first.value, isNull);
      expect(scrubbed.exceptions?.last.value, 'no duo <id>');
    });
  });

  group('error reporting', () {
    test('an unrecognised server error is reported and shown as an unknown failure', () {
      const error = PostgrestException(message: 'something new', code: 'XX000');
      expect(mapMatchingException(error), isA<UnknownFailure>());
      expect(reported, [error]);
    });

    test('a recognised server error becomes a typed failure and is not reported', () {
      expect(mapMatchingException(const PostgrestException(message: 'x', code: '54000')), isA<MatchingFailure>());
      expect(reported, isEmpty);
    });

    test('a provider that fails with a bug is reported; one with a typed failure is not', () {
      final container = ProviderContainer(observers: const [ErrorObserver()]);
      addTearDown(container.dispose);
      expect(() => container.read(_offline), throwsA(anything));
      expect(reported, isEmpty);
      expect(() => container.read(_broken), throwsA(anything));
      expect(reported.single, isA<StateError>());
    });
  });

  test('without a PostHog key the app sends no analytics', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(analyticsProvider), isA<NoAnalytics>());
  });

  test('every analytics event has a snake_case name and none repeats', () {
    final names = AnalyticsEvent.values.map((e) => e.wire).toList();
    expect(names.toSet().length, names.length);
    expect(names.every(RegExp(r'^[a-z]+(_[a-z]+)*$').hasMatch), isTrue);
  });
}
