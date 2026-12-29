import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/account/presentation/delete_account_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/email_code_controller.dart';
import '../../features/auth/presentation/email_code_screen.dart';
import '../../features/auth/presentation/password_gate.dart';
import '../../features/auth/presentation/set_password_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/duos/presentation/background_screen.dart';
import '../../features/duos/presentation/color_unlocked_screen.dart';
import '../../features/duos/presentation/join_duo_screen.dart';
import '../../features/duos/presentation/make_duo_screen.dart';
import '../../features/duos/presentation/pending_invite.dart';
import '../../features/duos/presentation/your_duos_screen.dart';
import '../../features/matching/presentation/discover_screen.dart';
import '../../features/matching/presentation/inbox_screen.dart';
import '../../features/matching/presentation/match_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/loading_screen.dart';
import '../../features/profile/presentation/me_screen.dart';
import '../../features/profile/presentation/profile_setup_screen.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import '../widgets/dd_tab_shell.dart';
import 'app_redirect.dart';
import 'fade_page.dart';
import 'opening_beat.dart';
import 'routes.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // Re-run redirects whenever sign-in, profile or a saved invite code changes.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(currentUserIdProvider, (_, _) => refresh.value++)
    ..listen(myProfileProvider, (_, _) => refresh.value++)
    ..listen(passwordGateProvider, (_, _) => refresh.value++)
    ..listen(openingBeatProvider, (_, _) => refresh.value++)
    ..listen(pendingInviteCodeProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => appRedirect(
      userId: ref.read(currentUserIdProvider),
      profile: ref.read(myProfileProvider),
      location: state.matchedLocation,
      openingBeatDone: ref.read(openingBeatProvider),
      needsPassword: ref.read(passwordGateProvider),
      pendingInviteCode: ref.read(pendingInviteCodeProvider),
    ),
    routes: [
      GoRoute(
        path: Routes.welcome,
        name: RouteNames.welcome,
        pageBuilder: (_, state) => fadePage(state, const WelcomeScreen()),
      ),
      GoRoute(path: Routes.signIn, name: RouteNames.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: Routes.createAccount,
        name: RouteNames.createAccount,
        builder: (_, _) => const EmailCodeScreen(key: ValueKey(EmailCodePurpose.createAccount)),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        name: RouteNames.forgotPassword,
        builder: (_, _) => const EmailCodeScreen(
          key: ValueKey(EmailCodePurpose.forgotPassword),
          purpose: EmailCodePurpose.forgotPassword,
        ),
      ),
      GoRoute(path: Routes.setPassword, name: RouteNames.setPassword, builder: (_, _) => const SetPasswordScreen()),
      GoRoute(path: Routes.loading, name: RouteNames.loading, builder: (_, _) => const LoadingScreen()),
      GoRoute(
        path: Routes.profileSetup,
        name: RouteNames.profileSetup,
        pageBuilder: (_, state) => fadePage(state, const ProfileSetupScreen()),
      ),
      GoRoute(path: Routes.join, name: RouteNames.join, builder: (_, _) => const JoinDuoScreen()),
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) => fadePage(state, DdTabShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.discover, name: RouteNames.discover, builder: (_, _) => const DiscoverScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.duos, name: RouteNames.duos, builder: (_, _) => const YourDuosScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.inbox, name: RouteNames.inbox, builder: (_, _) => const InboxScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.me, name: RouteNames.me, builder: (_, _) => const MeScreen())],
          ),
        ],
      ),
      GoRoute(
        path: Routes.makeDuo,
        name: RouteNames.makeDuo,
        builder: (_, state) => MakeDuoScreen(pendingDuoId: state.uri.queryParameters[Routes.duoIdParam]),
      ),
      GoRoute(
        path: Routes.duoUnlocked,
        name: RouteNames.duoUnlocked,
        builder: (_, state) => ColorUnlockedScreen(duoId: state.pathParameters['duoId'] ?? ''),
      ),
      GoRoute(path: Routes.background, name: RouteNames.background, builder: (_, _) => const BackgroundScreen()),
      GoRoute(path: Routes.editProfile, name: RouteNames.editProfile, builder: (_, _) => const EditProfileScreen()),
      GoRoute(
        path: Routes.deleteAccount,
        name: RouteNames.deleteAccount,
        builder: (_, _) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: Routes.match,
        name: RouteNames.match,
        builder: (_, state) => MatchScreen(matchId: state.pathParameters['matchId'] ?? ''),
      ),
      GoRoute(
        path: Routes.notifications,
        name: RouteNames.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.chat,
        name: RouteNames.chat,
        builder: (_, state) => ChatScreen(matchId: state.pathParameters['matchId'] ?? ''),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
