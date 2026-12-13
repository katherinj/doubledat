import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/dd_colors.dart';
import '../theme/dd_typography.dart';

/// Signed-in shell with the tab bar (DD-UXD-001 section 9, Tab bar): Discover, Duos, Inbox, Me.
class DdTabShell extends StatelessWidget {
  const DdTabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _height = 76.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: DdColors.border)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: _height,
            backgroundColor: DdColors.surface,
            surfaceTintColor: DdColors.surface,
            indicatorColor: DdColors.pink,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => DdText.label.copyWith(
                color: states.contains(WidgetState.selected) ? DdColors.ink : DdColors.inkMuted,
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (states) =>
                  IconThemeData(color: states.contains(WidgetState.selected) ? DdColors.ink : DdColors.inkMuted),
            ),
          ),
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.favorite_outline),
                selectedIcon: const Icon(Icons.favorite),
                label: l10n.tabDiscover,
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline),
                selectedIcon: const Icon(Icons.people),
                label: l10n.tabDuos,
              ),
              NavigationDestination(
                icon: const Icon(Icons.mail_outline),
                selectedIcon: const Icon(Icons.mail),
                label: l10n.tabInbox,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: l10n.tabMe,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
