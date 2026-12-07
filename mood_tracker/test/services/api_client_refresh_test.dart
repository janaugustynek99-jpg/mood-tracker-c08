// Testy zmiany z dossier/spec.md: AC1 i AC2.
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:mood_tracker/services/api_client.dart';
import 'package:mood_tracker/services/auth_service.dart';

class MockHttp extends Mock implements http.Client {}

class MockStorage extends Mock implements FlutterSecureStorage {}

class _FakeUri extends Fake implements Uri {}

void main() {
  setUpAll(() => registerFallbackValue(_FakeUri()));

  late MockHttp http_;
  late MockStorage storage;
  late Map<String, String> store;
  late ApiClient api;

  setUp(() {
    http_ = MockHttp();
    storage = MockStorage();
    store = {'access_token': 'old-access', 'refresh_token': 'old-refresh'};
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => store[i.namedArguments[#key]]);
    when(() => storage.write(
            key: any(named: 'key'), value: any(named: 'value')))
        .thenAnswer((i) async =>
            store[i.namedArguments[#key] as String] = i.namedArguments[#value] as String);
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((i) async => store.remove(i.namedArguments[#key]));
    final auth = AuthService(client: http_, storage: storage);
    api = ApiClient(baseUrl: 'http://t', authService: auth, client: http_);
  });

  void stubGet() {
    when(() => http_.get(any(), headers: any(named: 'headers'))).thenAnswer((i) async {
      final h = i.namedArguments[#headers] as Map<String, String>;
      return h['Authorization'] == 'Bearer new-access'
          ? http.Response('{"entries":[],"total":0}', 200)
          : http.Response('{"detail":"expired"}', 401);
    });
  }

  test('AC1: 401 → POST /auth/refresh → nowe tokeny zapisane → żądanie ponowione', () async {
    stubGet();
    when(() => http_.post(any())).thenAnswer((_) async => http.Response(
        jsonEncode({'access_token': 'new-access', 'refresh_token': 'new-refresh'}), 200));

    final data = await api.get('/moods');

    expect(data['total'], 0);
    final uri = verify(() => http_.post(captureAny())).captured.single as Uri;
    expect(uri.path, '/auth/refresh');
    expect(uri.queryParameters['refresh_token'], 'old-refresh');
    expect(store['access_token'], 'new-access');
    expect(store['refresh_token'], 'new-refresh');
    verify(() => http_.get(any(), headers: any(named: 'headers'))).called(2);
  });

  test('AC2: odświeżenie odrzucone (401) → tokeny usunięte, ApiException(401)', () async {
    stubGet();
    when(() => http_.post(any())).thenAnswer((_) async => http.Response('{}', 401));

    await expectLater(api.get('/moods'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)));
    expect(store.containsKey('access_token'), isFalse);
    expect(store.containsKey('refresh_token'), isFalse);
  });

  test('AC2: brak sieci przy odświeżaniu → tokeny zostają (użytkownik może być offline)', () async {
    stubGet();
    when(() => http_.post(any())).thenThrow(const SocketExceptionLike());

    await expectLater(api.get('/moods'), throwsA(isA<ApiException>()));
    expect(store['refresh_token'], 'old-refresh');
  });

  test('ponowienie najwyżej raz: drugi 401 po odświeżeniu nie wywołuje pętli', () async {
    when(() => http_.get(any(), headers: any(named: 'headers')))
        .thenAnswer((_) async => http.Response('{}', 401));
    when(() => http_.post(any())).thenAnswer((_) async => http.Response(
        jsonEncode({'access_token': 'a', 'refresh_token': 'r'}), 200));

    await expectLater(api.get('/moods'), throwsA(isA<ApiException>()));
    verify(() => http_.post(any())).called(1);
    verify(() => http_.get(any(), headers: any(named: 'headers'))).called(2);
  });
}

class SocketExceptionLike implements Exception {
  const SocketExceptionLike();
}
