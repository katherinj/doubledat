import '../../../l10n/app_localizations.dart';
import '../../matching/presentation/duo_names.dart';
import '../domain/app_notification.dart';

/// The line a D13 row shows. Names only, the same as its push.
String notificationText(AppLocalizations l10n, AppNotification n) {
  final other = duoDisplayName(l10n, n.data.duoName, n.data.names);
  final actor = n.data.actor ?? l10n.duosYourFriend;
  return switch (n.kind) {
    NotificationKind.likeToVeto => l10n.notificationLikeToVeto(actor, other),
    NotificationKind.likeVetoed => l10n.notificationLikeVetoed(actor, other),
    NotificationKind.match => n.data.newColor ? l10n.notificationMatchNewColor(other) : l10n.notificationMatch(other),
    NotificationKind.message => l10n.notificationMessage(other),
  };
}

/// "Just now", "5m ago", "3h ago", "Yesterday", "4 days ago", then the date.
String notificationAge(AppLocalizations l10n, DateTime at, DateTime now) {
  final age = now.difference(at);
  if (age.inMinutes < 1) return l10n.notificationJustNow;
  if (age.inHours < 1) return l10n.notificationMinutesAgo(age.inMinutes);
  if (isSameDay(at.toLocal(), now.toLocal())) return l10n.notificationHoursAgo(age.inHours);
  final days = dayIndex(now.toLocal()) - dayIndex(at.toLocal());
  if (days == 1) return l10n.notificationYesterday;
  if (days < 7) return l10n.notificationDaysAgo(days);
  return l10n.notificationDate(at.toLocal());
}

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Days since the epoch in local time, so "yesterday" means the calendar day, not 24 hours.
int dayIndex(DateTime local) => DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/ 86400000;
