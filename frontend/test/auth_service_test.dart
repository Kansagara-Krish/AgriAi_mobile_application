import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _MemoryTokenStore implements AuthTokenStore {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async {
    token = value;
  }

  @override
  Future<void> delete() async {
    token = null;
  }
}

void main() {
  const user = <String, dynamic>{
    'id': 42,
    'full_name': 'Test Farmer',
    'email': 'farmer@example.com',
    'role': 'farmer',
  };
  const token = 'test-access-token';
  const baseUrl = 'http://localhost:8000/api';

  test(
    'remembered token restores a session after a new service starts',
    () async {
      final tokenStore = _MemoryTokenStore();
      final loginClient = MockClient((request) async {
        expect(request.url.path, '/api/auth/login');
        return http.Response(
          jsonEncode({'access_token': token, 'user': user}),
          200,
        );
      });
      final loginService = AuthService(
        apiService: ApiService(baseUrl: baseUrl),
        tokenStore: tokenStore,
        client: loginClient,
      );
      await loginService.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: true,
      );
      expect(tokenStore.token, token);
      loginService.dispose();

      final restoreClient = MockClient((request) async {
        expect(request.url.path, '/api/auth/me');
        expect(request.headers['Authorization'], 'Bearer $token');
        return http.Response(jsonEncode(user), 200);
      });
      final restoredService = AuthService(
        apiService: ApiService(baseUrl: baseUrl),
        tokenStore: tokenStore,
        client: restoreClient,
      );
      expect(await restoredService.restoreSession(), user);
      expect(restoredService.apiService.authToken, token);
      restoredService.dispose();
    },
  );

  test('session does not persist when remember me is disabled', () async {
    final tokenStore = _MemoryTokenStore()..token = 'previous-token';
    final service = AuthService(
      apiService: ApiService(baseUrl: baseUrl),
      tokenStore: tokenStore,
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'access_token': token, 'user': user}),
          200,
        ),
      ),
    );
    await service.login(
      email: 'farmer@example.com',
      password: 'SecurePass123',
      rememberMe: false,
    );
    expect(tokenStore.token, isNull);
    expect(service.apiService.authToken, token);
    service.dispose();
  });

  test('login refuses to send credentials to a remote HTTP server', () async {
    final service = AuthService(
      apiService: ApiService(baseUrl: 'http://api.example.test:8000'),
      client: MockClient((_) async {
        fail('Credentials must not be sent over cleartext HTTP.');
      }),
    );

    await expectLater(
      service.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: false,
      ),
      throwsA(
        isA<AuthException>().having(
          (error) => error.code,
          'code',
          'insecure_connection',
        ),
      ),
    );
    service.dispose();
  });

  test('login can use HTTP for a private LAN backend', () async {
    final service = AuthService(
      apiService: ApiService(baseUrl: 'http://10.250.55.63:8000/api'),
      tokenStore: _MemoryTokenStore(),
      client: MockClient((request) async {
        expect(request.url.path, '/api/auth/login');
        return http.Response(
          jsonEncode({'access_token': token, 'user': user}),
          200,
        );
      }),
    );

    expect(
      await service.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: false,
      ),
      user,
    );
    service.dispose();
  });

  test('authentication requests do not follow redirects', () async {
    var requestCount = 0;
    final service = AuthService(
      apiService: ApiService(baseUrl: baseUrl),
      client: MockClient((request) async {
        requestCount++;
        expect(request.followRedirects, isFalse);
        return http.Response(
          '',
          302,
          headers: {'location': 'http://attacker.example.test/'},
        );
      }),
    );

    await expectLater(
      service.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: false,
      ),
      throwsA(isA<AuthException>()),
    );
    expect(requestCount, 1);
    service.dispose();
  });

  test('server URL normalization and credential transport policy', () {
    expect(
      ApiService.normalizeBaseUrl('https://api.example.test:8443'),
      'https://api.example.test:8443/api',
    );
    expect(
      ApiService.normalizeBaseUrl('https://api.example.test/root/api/'),
      'https://api.example.test/root/api',
    );
    expect(
      () => ApiService.normalizeBaseUrl('https://user:pass@api.example.test'),
      throwsFormatException,
    );
    expect(
      ApiService.normalizeBaseUrl('http://10.250.55.63:8000'),
      'http://10.250.55.63:8000/api',
    );
    expect(
      () => ApiService.normalizeBaseUrl('http://api.example.test:8000'),
      throwsFormatException,
    );
    expect(ApiService.isCredentialUrl('https://api.example.test/api'), isTrue);
    expect(ApiService.isCredentialUrl('http://localhost:8000/api'), isTrue);
    expect(ApiService.isCredentialUrl('http://10.250.55.63:8000/api'), isTrue);
    expect(ApiService.isCredentialUrl('http://192.168.1.5:8000/api'), isTrue);
    expect(ApiService.isCredentialUrl('http://172.16.0.1:8000/api'), isTrue);
    expect(ApiService.isCredentialUrl('http://172.15.0.1:8000/api'), isFalse);
    expect(ApiService.isCredentialUrl('http://api.example.test/api'), isFalse);
  });

  test('expired session is removed from secure token storage', () async {
    final tokenStore = _MemoryTokenStore()..token = 'expired-token';
    final service = AuthService(
      apiService: ApiService(baseUrl: baseUrl),
      tokenStore: tokenStore,
      client: MockClient(
        (_) async => http.Response('{"detail":"expired"}', 401),
      ),
    );
    expect(await service.restoreSession(), isNull);
    expect(tokenStore.token, isNull);
    expect(service.apiService.authToken, isNull);
    service.dispose();
  });

  test(
    'duplicate mobile registration response has a distinct error code',
    () async {
      final service = AuthService(
        apiService: ApiService(baseUrl: baseUrl),
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'detail': 'mobile_number_already_exists'}),
            409,
          ),
        ),
      );

      await expectLater(
        service.register(const {
          'full_name': 'Test Farmer',
          'email': 'farmer@example.com',
        }),
        throwsA(
          isA<AuthException>().having(
            (error) => error.code,
            'code',
            'mobile_number_exists',
          ),
        ),
      );
      service.dispose();
    },
  );
}
