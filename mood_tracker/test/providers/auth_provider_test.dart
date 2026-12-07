import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/providers/auth_provider.dart';
import 'package:mood_tracker/services/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

void main() {
  late MockAuthService authService;
  late ProviderContainer container;

  setUp(() {
    authService = MockAuthService();
    container = ProviderContainer(overrides: [
      authServiceProvider.overrideWithValue(authService),
    ]);
  });

  tearDown(() => container.dispose());

  test('initial state is AuthState.initial', () {
    expect(container.read(authProvider), AuthState.initial);
  });

  group('checkAuth', () {
    test('transitions to authenticated when a stored token exists', () async {
      when(() => authService.getAccessToken())
          .thenAnswer((_) async => 'stored-jwt');

      await container.read(authProvider.notifier).checkAuth();

      expect(container.read(authProvider), AuthState.authenticated);
    });

    test('transitions to unauthenticated when no token is stored', () async {
      when(() => authService.getAccessToken()).thenAnswer((_) async => null);

      await container.read(authProvider.notifier).checkAuth();

      expect(container.read(authProvider), AuthState.unauthenticated);
    });
  });

  group('login', () {
    test('emits loading then authenticated on success', () async {
      when(() => authService.login(any(), any())).thenAnswer((_) async {});

      final states = <AuthState>[];
      container.listen<AuthState>(
        authProvider,
        (_, next) => states.add(next),
      );

      await container
          .read(authProvider.notifier)
          .login('user@example.com', 'secret');

      expect(states, [AuthState.loading, AuthState.authenticated]);
    });

    test('emits loading then unauthenticated + rethrows on AuthException',
        () async {
      when(() => authService.login(any(), any()))
          .thenThrow(AuthException('Incorrect email or password.'));

      final states = <AuthState>[];
      container.listen<AuthState>(
        authProvider,
        (_, next) => states.add(next),
      );

      await expectLater(
        container.read(authProvider.notifier).login('user@example.com', 'bad'),
        throwsA(isA<AuthException>()),
      );

      expect(states, [AuthState.loading, AuthState.unauthenticated]);
    });
  });

  group('logout', () {
    test('deletes tokens and transitions to unauthenticated', () async {
      when(() => authService.deleteTokens()).thenAnswer((_) async {});

      await container.read(authProvider.notifier).logout();

      verify(() => authService.deleteTokens()).called(1);
      expect(container.read(authProvider), AuthState.unauthenticated);
    });
  });
}
