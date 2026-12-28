import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/dd_colors.dart';
import 'core/theme/dd_theme.dart';
import 'features/notifications/presentation/push_setup.dart';
import 'features/profile/data/profile_repository.dart';
import 'l10n/app_localizations.dart';

class DoubleDatApp extends ConsumerWidget {
  const DoubleDatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    // Registers for pushes in the background; nothing on screen depends on it.
    ref.listen(pushSetupProvider, (_, _) {});
    final backgroundKey = switch (ref.watch(myProfileProvider)) {
      AsyncData(:final value?) => value.backgroundColor,
      _ => DdAppColors.white.key,
    };

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: ddTheme(background: DdAppColors.byKey(backgroundKey)),
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      // Dark status bar icons unless a screen asks for light ones, as the sticker screens do. Without this the
      // light icons would stay on after leaving them, invisible on white.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
