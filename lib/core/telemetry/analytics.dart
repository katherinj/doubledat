import 'dart:async';

import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/env.dart';

part 'analytics.g.dart';

/// Every product event the app may send (DD-TDD-001 section 13: funnels). The allow-list is this enum: events
/// carry no properties, so names, orientation, location, message text and ids can never be attached.
enum AnalyticsEvent {
  profileCompleted('profile_completed'),
  inviteCreated('invite_created'),
  inviteAccepted('invite_accepted'),
  duoCreated('duo_created'),
  duoLiked('duo_liked'),
  duoPassed('duo_passed'),
  likeApproved('like_approved'),
  likeVetoed('like_vetoed'),
  messageSent('message_sent'),
  reportFiled('report_filed'),
  unmatched('unmatched'),
  duoLeft('duo_left'),
  accountDeletionRequested('account_deletion_requested');

  const AnalyticsEvent(this.wire);

  /// The event name PostHog stores.
  final String wire;
}

abstract interface class Analytics {
  /// Records [event]. Never throws and never waits on the network.
  void track(AnalyticsEvent event);
}

/// Used when no PostHog key is set: local runs, tests and CI.
final class NoAnalytics implements Analytics {
  const NoAnalytics();

  @override
  void track(AnalyticsEvent event) {}
}

/// Sends events to PostHog under its anonymous per-install id. The app never calls identify, so events are not
/// tied to the Supabase user id or email.
final class PostHogAnalytics implements Analytics {
  const PostHogAnalytics();

  /// Privacy settings from DD-TDD-001 section 12: no session replay, no person profiles, no GeoIP lookup,
  /// no surveys or feature flags, no error capture (Sentry does that).
  static PostHogConfig config() {
    final config = PostHogConfig(Env.posthogKey)
      ..sessionReplay = false
      ..personProfiles = PostHogPersonProfiles.never
      ..disableGeoIp = true
      ..surveys = false
      ..preloadFeatureFlags = false
      ..sendFeatureFlagEvent = false
      ..debug = false;
    config.rageClickConfig.enabled = false;
    if (Env.posthogHost.isNotEmpty) config.host = Env.posthogHost;
    return config;
  }

  @override
  void track(AnalyticsEvent event) {
    unawaited(Posthog().capture(eventName: event.wire, properties: {'app_env': Env.appEnv}).catchError((Object _) {}));
  }
}

@Riverpod(keepAlive: true)
Analytics analytics(Ref ref) => Env.analyticsOn ? const PostHogAnalytics() : const NoAnalytics();
