import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_notification.freezed.dart';
part 'app_notification.g.dart';

/// Matches `public.notification_kind`. Message rows are pushes only and never listed.
enum NotificationKind {
  @JsonValue('like_to_veto')
  likeToVeto,
  @JsonValue('like_vetoed')
  likeVetoed,
  match,
  message,
}

/// The names stored with a notification: the other duo, who acted, and for a match its mix.
@freezed
abstract class NotificationData with _$NotificationData {
  const factory NotificationData({
    String? duoName,
    @Default(<String>[]) List<String> names,
    String? actor,
    String? mixColor,
    @Default(false) bool newColor,
  }) = _NotificationData;

  factory NotificationData.fromJson(Map<String, Object?> json) => _$NotificationDataFromJson(json);
}

/// A row of D13 Notifications (`public.notifications`).
@freezed
abstract class AppNotification with _$AppNotification {
  const AppNotification._();

  const factory AppNotification({
    required String id,
    required NotificationKind kind,
    required String duoId,
    String? likeId,
    String? matchId,
    @Default(NotificationData()) NotificationData data,
    required DateTime createdAt,
    DateTime? readAt,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, Object?> json) => _$AppNotificationFromJson(json);

  bool get unread => readAt == null;
}
