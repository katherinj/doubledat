import 'package:double_dat/core/errors/failure.dart';
import 'package:double_dat/features/auth/presentation/email_code_screen.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  Future<void> toCodeStep(WidgetTester tester, FakeAuthRepository auth) async {
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the email step', (tester) async {
    await pumpScreen(tester, const EmailCodeScreen());
    expect(find.bySemanticsLabel("What's your email?"), findsOneWidget);
    expect(find.text('Send code'), findsOneWidget);
  });

  testWidgets('an invalid email shows a friendly error and sends nothing', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'not-an-email');
    await tester.tap(find.text('Send code'));
    await tester.pump();
    expect(find.text('Enter an email like name@example.com.'), findsOneWidget);
    expect(auth.sentCodesTo, isEmpty);
  });

  testWidgets('a valid email sends a code and moves to the code step', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), '  Kat@Example.test ');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(auth.sentCodesTo, ['kat@example.test']);
    expect(find.bySemanticsLabel('Check your email'), findsOneWidget);
    expect(find.text('We sent a 6-digit code to kat@example.test. Type it in below.'), findsOneWidget);
  });

  testWidgets('a network failure shows the connection message', (tester) async {
    final auth = FakeAuthRepository()..nextFailure = const NetworkFailure();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(find.text("We couldn't reach Double Dat. Check your connection and try again."), findsOneWidget);
    expect(find.bySemanticsLabel("What's your email?"), findsOneWidget);
  });

  testWidgets('a wrong code shows the invalid-code message', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '000000');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text("That code didn't work. Check it or send a new one."), findsOneWidget);
  });

  testWidgets('a deleted account says the email is not free yet, not that the code is wrong', (tester) async {
    final auth = FakeAuthRepository();
    await toCodeStep(tester, auth);
    auth.nextFailure = const EmailUnavailableFailure();
    await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
    await tester.pumpAndSettle();
    expect(
      find.text("This email can't be used right now. If you just deleted your account, try again in a day."),
      findsOneWidget,
    );
  });

  testWidgets('a code with an empty box is not sent and says what is missing', (tester) async {
    final auth = FakeAuthRepository();
    await toCodeStep(tester, auth);
    await tester.enterText(find.byType(EditableText), '12345');
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();
    expect(find.text('Fill in all 6 numbers.'), findsOneWidget);
    expect(auth.verified, isEmpty);
  });

  testWidgets('after a wrong code one digit can be fixed, and only the change sends it again', (tester) async {
    final auth = FakeAuthRepository();
    await toCodeStep(tester, auth);
    await tester.enterText(find.byType(EditableText), '123056');
    await tester.pumpAndSettle();
    expect(find.text("That code didn't work. Check it or send a new one."), findsOneWidget);
    expect(auth.verified, hasLength(1));

    final boxes = tester.getRect(find.byKey(const ValueKey('code')));
    await tester.tapAt(Offset(boxes.left + boxes.width * 3.5 / 6, boxes.center.dy));
    await tester.pumpAndSettle();
    expect(auth.verified, hasLength(1));

    final field = tester.widget<EditableText>(find.byType(EditableText)).controller;
    expect(field.text, '123056');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: '123456', selection: TextSelection.collapsed(offset: 4)),
    );
    await tester.pumpAndSettle();
    expect(auth.verified.last.code, FakeAuthRepository.validCode);
    expect(auth.verified, hasLength(2));
  });

  testWidgets('the code field accepts digits only, up to 6', (tester) async {
    await pumpScreen(tester, const EmailCodeScreen());
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '12ab345678');
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, '123456');
  });

  testWidgets('the cursor is in the first empty box, also after tapping the XO', (tester) async {
    await toCodeStep(tester, FakeAuthRepository());
    final cursor = find.byKey(const ValueKey('codeCursor'));
    final boxes = tester.getRect(find.byKey(const ValueKey('code')));
    expect(tester.getCenter(cursor).dx, inInclusiveRange(boxes.left, boxes.left + boxes.width / 6));

    await tester.enterText(find.byType(EditableText), '12');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(cursor, findsNothing);

    await tester.tap(find.text('XO').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.getCenter(cursor).dx, inInclusiveRange(boxes.left + boxes.width / 3, boxes.left + boxes.width / 2));
  });

  testWidgets('a tap on iOS or press and hold on Android offers Paste, and pasting the code signs in', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' => {'text': 'XO-${FakeAuthRepository.validCode}'},
        // As when the code was copied after the box last checked.
        'Clipboard.hasStrings' => {'value': false},
        _ => null,
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final auth = FakeAuthRepository();
    await toCodeStep(tester, auth);
    final boxes = find.byKey(const ValueKey('code'));
    await (defaultTargetPlatform == TargetPlatform.iOS ? tester.tap(boxes) : tester.longPress(boxes));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paste'));
    await tester.pumpAndSettle();
    expect(auth.verified.single.code, FakeAuthRepository.validCode);
    expect(auth.currentUserId, FakeAuthRepository.userIdForEmail);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('the example email goes away in the box and comes back if it is left empty', (tester) async {
    await pumpScreen(tester, const EmailCodeScreen());
    expect(find.text('you@email.com'), findsOneWidget);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.text('you@email.com'), findsNothing);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('you@email.com'), findsOneWidget);
  });

  testWidgets('a correct code signs the person in as soon as the sixth digit is typed', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), FakeAuthRepository.validCode);
    await tester.pumpAndSettle();
    expect(auth.currentUserId, FakeAuthRepository.userIdForEmail);
  });

  testWidgets('"Wrong email? Change it" goes back to the email step', (tester) async {
    await pumpScreen(tester, const EmailCodeScreen());
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wrong email? Change it'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel("What's your email?"), findsOneWidget);
  });

  testWidgets('a new code can be sent after a minute, and the wait starts over', (tester) async {
    final auth = FakeAuthRepository();
    await pumpScreen(tester, const EmailCodeScreen(), auth: auth);
    await tester.enterText(find.byType(EditableText), 'kat@example.test');
    await tester.tap(find.text('Send code'));
    await tester.pump();
    await tester.pump();
    expect(find.text("Didn't get a code? Resend in 1:00"), findsOneWidget);
    await tester.tap(find.text("Didn't get a code? Resend in 1:00"));
    expect(auth.sentCodesTo, hasLength(1));

    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.tap(find.text("Didn't get a code? Resend code"));
    await tester.pump();
    await tester.pump();
    expect(auth.sentCodesTo, hasLength(2));
    expect(find.text("Didn't get a code? Resend in 1:00"), findsOneWidget);
  });
}
