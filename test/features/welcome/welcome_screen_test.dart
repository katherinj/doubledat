import 'package:double_dat/features/welcome/presentation/welcome_cards.dart';
import 'package:double_dat/features/welcome/presentation/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the logo, headline and both ways in', (tester) async {
    await pumpScreen(tester, const WelcomeScreen());
    expect(find.text('double dat'), findsOneWidget);
    expect(find.text('Better dates come in pairs'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('the decorative cards are hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester, const WelcomeScreen());
    expect(find.bySemanticsLabel('You two'), findsNothing);
    handle.dispose();
  });

  testWidgets('fits a small phone with large text without overflowing', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpScreen(tester, const WelcomeScreen());
    expect(tester.takeException(), isNull);
  });

  List<double> heroOpacities(WidgetTester tester) => tester
      .widgetList<Opacity>(find.descendant(of: find.byType(WelcomeCards), matching: find.byType(Opacity)))
      .map((o) => o.opacity)
      .toList();

  testWidgets('the sparkles twinkle on a loop, each at its own moment', (tester) async {
    await pumpScreen(tester, const WelcomeScreen());

    final before = heroOpacities(tester);
    expect(before, hasLength(3));
    expect(before.toSet(), hasLength(3), reason: 'the three sparkles start at different points of the loop');

    await tester.pump(const Duration(milliseconds: 1200));
    expect(heroOpacities(tester), isNot(before));
    expect(tester.binding.hasScheduledFrame, isTrue, reason: 'the loop keeps going');
  });

  testWidgets('with Reduce Motion on, the sparkles and hearts hold still', (tester) async {
    holdStill(tester);
    await pumpScreen(tester, const WelcomeScreen());
    await tester.pumpAndSettle();

    expect(heroOpacities(tester), isEmpty);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
