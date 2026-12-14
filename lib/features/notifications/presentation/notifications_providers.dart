import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/notifications_repository.dart';
import '../domain/app_notification.dart';

part 'notifications_providers.g.dart';

/// My notifications for D13, newest first.
@riverpod
Future<List<AppNotification>> myNotifications(Ref ref) => ref.watch(notificationsRepositoryProvider).fetch();

/// Whether the bell shows its dot. A failed load shows no dot rather than an error.
@riverpod
bool hasUnreadNotifications(Ref ref) => ref.watch(myNotificationsProvider).value?.any((n) => n.unread) ?? false;
