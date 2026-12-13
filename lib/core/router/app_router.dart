import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/loading_screen.dart';
import '../../features/profile/presentation/me_screen.dart';
import '../../features/profile/presentation/profile_setup_screen.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import 'app_redirect.dart';
import 'routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-run redirects whenever sign-in or profile state changes.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(currentUserIdProvider, (_, _) => refresh.value++)
    ..listen(myProfileProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      userId: ref.read(currentUserIdProvider),
      profile: ref.read(myProfileProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: Routes.welcome, name: RouteNames.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.signIn, name: RouteNames.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.loading, name: RouteNames.loading, builder: (_, _) => const LoadingScreen()),
      GoRoute(path: Routes.profileSetup, name: RouteNames.profileSetup, builder: (_, _) => const ProfileSetupScreen()),
      GoRoute(path: Routes.me, name: RouteNames.me, builder: (_, _) => const MeScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
