import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/services/auth_service.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _FakeUri extends Fake implements Uri {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeUri());
    registerFallbackValue(<String, String>{});
  });

  late MockHttpClient client;
  late MockSecureStorage storage;
  late AuthService auth;

  setUp(() {
    client = MockHttpClient();
    storage = MockSecureStorage();
    auth = AuthService(client: client, storage: storage);

    when(() => storage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        )).thenAnswer((_) async {});
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((_) async => null);
  });

  group('AuthService.login', () {
    test('sends form-encoded credentials with `username` field (OAuth2)',
        () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
          jsonEncode({
            'access_token': 'access-jwt',
            'refresh_token': 'refresh-jwt',
          }),
          200));

      await auth.login('user@example.com', 'secret');

      final captured = verify(() => client.post(
            captureAny(),
            headers: captureAny(named: 'headers'),
            body: captureAny(named: 'body'),
          )).captured;

      final uri = captured[0] as Uri;
      final headers = captured[1] as Map<String, String>;
      final body = captured[2] as Map<String, String>;

      expect(uri.path, '/auth/login');
      expect(headers['Content-Type'], 'application/x-www-form-urlencoded');
      expect(body['username'], 'user@example.com');
      expect(body['password'], 'secret');
    });

    test('saves both tokens on a 200 response', () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
          jsonEncode({
            'access_token': 'access-jwt',
            'refresh_token': 'refresh-jwt',
          }),
          200));

      await auth.login('user@example.com', 'secret');

      verify(() => storage.write(key: 'access_token', value: 'access-jwt'))
          .called(1);
      verify(() => storage.write(key: 'refresh_token', value: 'refresh-jwt'))
          .called(1);
    });

    test('throws AuthException on 401 with the standard message', () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('Unauthorized', 401));

      await expectLater(
        auth.login('user@example.com', 'wrong-password'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            'Incorrect email or password.',
          ),
        ),
      );

      verifyNever(() => storage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ));
    });

    test('throws generic AuthException on a 500 server error', () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('boom', 500));

      await expectLater(
        auth.login('user@example.com', 'secret'),
        throwsA(isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Login failed. Please try again.',
        )),
      );
    });
  });

  group('AuthService.register', () {
    test('sends JSON body and returns on 201', () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('', 201));

      await auth.register('user@example.com', 'newuser', 'secret');

      final captured = verify(() => client.post(
            captureAny(),
            headers: captureAny(named: 'headers'),
            body: captureAny(named: 'body'),
          )).captured;

      expect((captured[0] as Uri).path, '/auth/register');
      expect((captured[1] as Map<String, String>)['Content-Type'],
          'application/json');
      final decoded = jsonDecode(captured[2] as String) as Map<String, dynamic>;
      expect(decoded['email'], 'user@example.com');
      expect(decoded['username'], 'newuser');
      expect(decoded['password'], 'secret');
    });

    test('rethrows server `detail` on 400 (e.g., email already in use)',
        () async {
      when(() => client.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(
            jsonEncode({'detail': 'Email already registered'}),
            400,
          ));

      await expectLater(
        auth.register('taken@example.com', 'newuser', 'secret'),
        throwsA(isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Email already registered',
        )),
      );
    });
  });

  group('AuthService.deleteTokens (logout)', () {
    test('deletes both keys from secure storage', () async {
      when(() => storage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await auth.deleteTokens();

      verify(() => storage.delete(key: 'access_token')).called(1);
      verify(() => storage.delete(key: 'refresh_token')).called(1);
    });
  });
}
