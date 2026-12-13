import '../../../l10n/app_localizations.dart';
import '../../duos/domain/duo.dart';

/// A duo's name, or its members' first names ("Jess & Priya") when it has none.
String duoDisplayName(AppLocalizations l10n, String? name, List<String> firstNames) {
  if (name != null && name.trim().isNotEmpty) return name.trim();
  return switch (firstNames) {
    [final first, final second, ...] => l10n.duoPairName(first, second),
    [final only] => only,
    [] => l10n.duosYourFriend,
  };
}

/// One of my duos by name, or "Kat & Maya".
String myDuoDisplayName(AppLocalizations l10n, MyDuo myDuo, String myName) =>
    duoDisplayName(l10n, myDuo.duo.name, [myName, myDuo.partner?.firstName ?? l10n.duosYourFriend]);

/// My friend's first name in one of my duos.
String partnerName(AppLocalizations l10n, MyDuo myDuo) => myDuo.partner?.firstName ?? l10n.duosYourFriend;
