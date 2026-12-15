import 'dart:io';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/telemetry/error_reporter.dart';
import '../domain/app_notification.dart';

part 'notifications_repository.g.dart';

/// D13 Notifications: what happened to me. Rows are written by the database; I can only read and mark them read.
abstract interface class NotificationsRepository {
  /// My newest notifications, newest first, without message rows (those are pushes only).
  Future<List<AppNotification>> fetch();

  /// Marks these read, or all of mine when [ids] is null.
  Future<void> markRead({List<String>? ids});
}

/// How many rows D13 shows.
const notificationsPageSize = 100;

class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<AppNotification>> fetch() => _guard(() async {
    final rows = await _client
        .from('notifications')
        .select('id, kind, duo_id, like_id, match_id, data, created_at, read_at')
        .neq('kind', 'message')
        .order('created_at', ascending: false)
        .limit(notificationsPageSize);
    return [for (final row in rows) AppNotification.fromJson(row)];
  });

  @override
  Future<void> markRead({List<String>? ids}) =>
      _guard(() => _client.rpc<void>('mark_notifications_read', params: {'p_ids': ids}));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Failure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' => const NotSignedInFailure(),
        _ => unexpected(e),
      };
    } on SocketException {
      throw const NetworkFailure();
    } on AuthException {
      throw const NotSignedInFailure();
    }
  }
}

@Riverpod(keepAlive: true)
NotificationsRepository notificationsRepository(Ref ref) => SupabaseNotificationsRepository(Supabase.instance.client);
