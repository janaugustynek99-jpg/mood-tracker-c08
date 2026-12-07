import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/providers/auth_provider.dart';
import 'package:mood_tracker/screens/login_screen.dart';
import 'package:mood_tracker/services/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockAuthService authService;

  setUp(() {
    authService = MockAuthService();
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(authService),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
  }

  testWidgets('renders email and password fields', (tester) async {
    await pumpLogin(tester);

    expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign In'), findsOneWidget);
  });

  testWidgets('Sign In tap calls login() with form values', (tester) async {
    when(() => authService.login(any(), any())).thenAnswer((_) async {});

    await pumpLogin(tester);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'user@test.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'pw123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    verify(() => authService.login('user@test.com', 'pw123')).called(1);
  });

  testWidgets('shows SnackBar with AuthException message on failure',
      (tester) async {
    when(() => authService.login(any(), any()))
        .thenThrow(AuthException('Incorrect email or password.'));

    await pumpLogin(tester);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'user@test.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('validator: empty email blocks submit', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'pw');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    verifyNever(() => authService.login(any(), any()));
  });
}
