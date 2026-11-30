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
}
