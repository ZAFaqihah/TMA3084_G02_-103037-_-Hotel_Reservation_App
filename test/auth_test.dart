import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_08_widgets/auth_service.dart';
import 'package:lesson_08_widgets/auth_validators.dart';
import 'package:lesson_08_widgets/login_page.dart';
import 'package:lesson_08_widgets/signup_page.dart';
import 'package:lesson_08_widgets/startup_page.dart';

void main() {
  group('auth validators', () {
    test('password needs 6 characters', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword('12345'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });
    test('confirm must match', () {
      expect(validateConfirmPassword('abcdef', ''), isNotNull);
      expect(validateConfirmPassword('abcdef', 'abcdeg'), isNotNull);
      expect(validateConfirmPassword('abcdef', 'abcdef'), isNull);
    });
    test('email must look like an email', () {
      expect(validateAuthEmail(''), isNotNull);
      expect(validateAuthEmail('abc'), isNotNull);
      expect(validateAuthEmail('a@b.com'), isNull);
    });
  });

  group('FakeAuthService', () {
    test('sign up, sign out, sign in', () async {
      final auth = FakeAuthService();
      await auth.signUp('a@b.com', '123456');
      expect(auth.currentEmail, 'a@b.com');
      await auth.signOut();
      expect(auth.currentEmail, isNull);
      await auth.signIn('a@b.com', '123456');
      expect(auth.currentEmail, 'a@b.com');
    });
    test('duplicate and wrong password throw', () async {
      final auth = FakeAuthService();
      await auth.signUp('a@b.com', '123456');
      expect(() => auth.signUp('a@b.com', 'x'), throwsA(isA<AuthException>()));
      expect(
        () => auth.signIn('a@b.com', 'bad'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  testWidgets('startup page has both buttons and opens each form', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(home: StartupPage(auth: auth)));
    expect(find.text('New User Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    await tester.tap(find.text('New User Account'));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);
  });

  testWidgets('sign-up shows errors for empty fields and mismatch', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(home: SignUpPage(auth: auth)));

    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123456',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      '654321',
    );
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(auth.currentEmail, isNull);
  });

  testWidgets('valid sign-up creates the account', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(home: SignUpPage(auth: auth)));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '123456',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      '123456',
    );
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(auth.currentEmail, 'a@b.com');
  });

  testWidgets('login shows the error message for a wrong password', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await auth.signUp('a@b.com', '123456');
    await auth.signOut();
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: auth)));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'a@b.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'nope',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(auth.currentEmail, isNull);
  });
}
