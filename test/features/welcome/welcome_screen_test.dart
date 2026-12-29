import 'package:double_dat/core/links/link_opener.dart';
import 'package:double_dat/core/theme/dd_sticker.dart';
import 'package:double_dat/core/widgets/sticker/dd_sticker_sparkle.dart';
import 'package:double_dat/features/welcome/presentation/welcome_screen.dart';
import 'package:double_dat/features/welcome/presentation/widgets/welcome_legal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

/// Taps a link in the legal line, which starts below the test screen's bottom edge.
Future<void> _tapLink(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.byType(WelcomeLegal));
  await tester.pump();
  await tester.tapOnText(find.textRange.ofSubstring(label));
}

void main() {
  testWidgets('shows the logo, tagline and both ways in, on blue', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester, const WelcomeScreen());
    expect(find.bySemanticsLabel('double dat'), findsOneWidget);
    expect(find.text('Two Friends. Two Strangers\nOne Date'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, DdSticker.blue);
    handle.dispose();
  });

  testWidgets('the sparkles twinkle and drift, each at its own pace', (tester) async {
    await pumpScreen(tester, const WelcomeScreen());
    List<Rect> places() => [
      for (final sparkle in find.byType(DdStickerSparkle).evaluate()) tester.getRect(find.byWidget(sparkle.widget)),
    ];
    final before = places();
    await tester.pump(const Duration(milliseconds: 700));
    final after = places();
    expect(before, hasLength(4));
    final moves = {for (var i = 0; i < 4; i++) after[i].center - before[i].center};
    expect(moves, hasLength(4));
    expect(moves, isNot(contains(Offset.zero)));
  });

  testWidgets('the sparkles only drift up and down, by a pixel at most each way', (tester) async {
    await pumpScreen(tester, const WelcomeScreen());
    final paths = List.generate(4, (_) => <Offset>[]);
    for (var second = 0; second < 10; second++) {
      final sparkles = find.byType(DdStickerSparkle);
      for (var i = 0; i < 4; i++) {
        paths[i].add(tester.getCenter(sparkles.at(i)));
      }
      await tester.pump(const Duration(seconds: 1));
    }
    for (final path in paths) {
      final heights = path.map((point) => point.dy).toList()..sort();
      expect(heights.last - heights.first, inExclusiveRange(1, 2.01));
      for (final point in path) {
        expect(point.dx, moreOrLessEquals(path.first.dx, epsilon: 0.01));
      }
    }
  });

  testWidgets('with Reduce Motion on, the sparkles hold still', (tester) async {
    holdStill(tester);
    await pumpScreen(tester, const WelcomeScreen());
    await tester.pumpAndSettle();
    expect(find.byType(DdStickerSparkle), findsNWidgets(4));
  });

  final screens = {'Create an account': "What's your email?", 'Sign in': 'Welcome back'};
  for (final MapEntry(key: button, value: heading) in screens.entries) {
    testWidgets('$button opens "$heading"', (tester) async {
      await pumpRouted(tester, auth: FakeAuthRepository());
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(heading), findsOneWidget);
    });
  }

  final pages = {
    'Terms': 'https://doubledat.co/terms/',
    'Privacy Policy': 'https://doubledat.co/privacy/',
    'Cookies Policy': 'https://doubledat.co/cookies/',
  };
  for (final MapEntry(key: label, value: url) in pages.entries) {
    testWidgets('the $label link opens its page', (tester) async {
      final links = FakeLinkOpener();
      await pumpScreen(tester, const WelcomeScreen(), extraOverrides: [linkOpenerProvider.overrideWithValue(links)]);
      await _tapLink(tester, label);
      await tester.pump();
      expect(links.opened, [Uri.parse(url)]);
    });
  }

  testWidgets('says so when a page cannot be opened', (tester) async {
    await pumpScreen(
      tester,
      const WelcomeScreen(),
      extraOverrides: [linkOpenerProvider.overrideWithValue(FakeLinkOpener(opens: false))],
    );
    await _tapLink(tester, 'Terms');
    await tester.pump();
    expect(find.text("We couldn't open that page. Try again."), findsOneWidget);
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
}
