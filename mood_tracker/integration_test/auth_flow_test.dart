import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mood_tracker/main.dart';
import 'package:mood_tracker/providers/auth_provider.dart';
import 'package:mood_tracker/screens/home_screen.dart';
import 'package:mood_tracker/screens/login_screen.dart';
import 'package:mood_tracker/services/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MockAuthService authService;

  setUp(() {
    authService = MockAuthService();
  });

  testWidgets('cold-start with no token → LoginScreen → enter creds → HomeScreen',
      (tester) async {
    when(() => authService.getAccessToken()).thenAnswer((_) async => null);
    when(() => authService.login('user@test.com', 'pw'))
        .thenAnswer((_) async {});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(authService),
        ],
        child: const MoodTrackerApp(),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'user@test.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'pw');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('cold-start with stored token → straight to HomeScreen',
      (tester) async {
    when(() => authService.getAccessToken())
        .thenAnswer((_) async => 'existing-token');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(authService),
        ],
        child: const MoodTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('failed login keeps user on LoginScreen with SnackBar',
      (tester) async {
    when(() => authService.getAccessToken()).thenAnswer((_) async => null);
    when(() => authService.login(any(), any()))
        .thenThrow(AuthException('Incorrect email or password.'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(authService),
        ],
        child: const MoodTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'user@test.com');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });
}
