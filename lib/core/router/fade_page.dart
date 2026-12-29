import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/dd_motion.dart';

/// A page that fades in instead of sliding, for the screens the splash leads to.
CustomTransitionPage<void> fadePage(GoRouterState state, Widget child) => CustomTransitionPage(
  key: state.pageKey,
  name: state.name,
  transitionDuration: DdMotion.screenFade,
  reverseTransitionDuration: DdMotion.screenFade,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
    child: child,
  ),
  child: child,
);
