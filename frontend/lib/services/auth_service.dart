import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

class AuthException implements Exception {
  const AuthException(this.code, {this.statusCode, this.message});

  final String code;
  final int? statusCode;
  final String? message;
}

abstract interface class AuthTokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class SecureAuthTokenStore implements AuthTokenStore {
  SecureAuthTokenStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: AuthService.tokenKey);
    } on PlatformException {
      throw const AuthException('storage');
    } on MissingPluginException {
      throw const AuthException('storage');
    }
  }

  @override
  Future<void> write(String token) async {
    try {
      await _storage.write(key: AuthService.tokenKey, value: token);
    } on PlatformException {
      throw const AuthException('storage');
    } on MissingPluginException {
      throw const AuthException('storage');
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: AuthService.tokenKey);
    } on PlatformException {
      throw const AuthException('storage');
    } on MissingPluginException {
      throw const AuthException('storage');
    }
  }
}

class AuthService {
  AuthService({
    required this.apiService,
    AuthTokenStore? tokenStore,
    http.Client? client,
  }) : _tokenStore = tokenStore ?? SecureAuthTokenStore(),
       _client = client ?? http.Client();

  static const tokenKey = 'agriai_access_token';
  final ApiService apiService;
  final AuthTokenStore _tokenStore;
  final http.Client _client;

  void dispose() => _client.close();

  Future<Map<String, dynamic>?> restoreSession() async {
    final token = await _tokenStore.read();
    if (token == null || token.isEmpty) return null;

    apiService.authToken = token;
    try {
      return await getCurrentUser();
    } on AuthException catch (error) {
      if (error.statusCode == 401) {
        await clearSession();
        return null;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final response = await _post('login', {
      'email': email.trim(),
      'password': password,
    });
    final data = _decode(response);
    final token = data['access_token'] as String?;
    final user = data['user'];
    if (token == null || user is! Map<String, dynamic>) {
      throw const AuthException('invalid_response');
    }

    if (rememberMe) {
      await _tokenStore.write(token);
    } else {
      await _tokenStore.delete();
    }
    apiService.authToken = token;
    return user;
  }

  Future<Map<String, dynamic>> register(Map<String, String> values) async {
    final response = await _post('register', values);
    return _decode(response);
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final token = apiService.authToken;
    if (token == null) {
      throw const AuthException('authentication_required', statusCode: 401);
    }
    _requireSecureCredentialTransport();
    final response = await _request(
      () => _sendWithoutRedirect(
        'GET',
        Uri.parse('${apiService.baseUrl}/auth/me'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 15)),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> updateProfile(
    Map<String, Object?> values,
  ) async {
    final token = apiService.authToken;
    if (token == null) {
      throw const AuthException('authentication_required', statusCode: 401);
    }
    _requireSecureCredentialTransport();
    final response = await _request(
      () => _sendWithoutRedirect(
        'PUT',
        Uri.parse('${apiService.baseUrl}/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(values),
      ).timeout(const Duration(seconds: 15)),
    );
    return _decode(response);
  }

  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    final response = await _post('forgot-password', {'email': email.trim()});
    return _decode(response);
  }

  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final response = await _post('verify-reset-code', {
      'email': email.trim(),
      'code': code.trim(),
    });
    _decode(response);
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final response = await _post('reset-password', {
      'email': email.trim(),
      'code': code.trim(),
      'new_password': newPassword,
    });
    _decode(response);
  }

  Future<void> logout() async {
    final token = apiService.authToken;
    AuthException? requestFailure;
    if (token != null) {
      try {
        _requireSecureCredentialTransport();
        final response = await _request(
          () => _sendWithoutRedirect(
            'POST',
            Uri.parse('${apiService.baseUrl}/auth/logout'),
            headers: {'Authorization': 'Bearer $token'},
          ).timeout(const Duration(seconds: 10)),
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          requestFailure = AuthException(
            _errorCode(response),
            statusCode: response.statusCode,
          );
        }
      } on AuthException catch (error) {
        requestFailure = error;
      }
    }
    await clearSession();
    if (requestFailure != null) throw requestFailure;
  }

  Future<void> clearSession() async {
    apiService.authToken = null;
    await _tokenStore.delete();
  }

  Future<http.Response> _post(String endpoint, Map<String, Object?> body) {
    _requireSecureCredentialTransport();
    return _request(
      () => _sendWithoutRedirect(
        'POST',
        Uri.parse('${apiService.baseUrl}/auth/$endpoint'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 15)),
    );
  }

  Future<http.Response> _sendWithoutRedirect(
    String method,
    Uri uri, {
    required Map<String, String> headers,
    String? body,
  }) async {
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers.addAll(headers);
    if (body != null) request.body = body;
    return http.Response.fromStream(await _client.send(request));
  }

  void _requireSecureCredentialTransport() {
    if (!apiService.isCredentialTransportSecure) {
      throw const AuthException('insecure_connection');
    }
  }

  Future<http.Response> _request(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request();
    } on TimeoutException {
      throw const AuthException('network');
    } on http.ClientException {
      throw const AuthException('network');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildException(response);
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AuthException('invalid_response');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const AuthException('invalid_response');
    }
    return decoded;
  }

  AuthException _buildException(http.Response response) {
    if (response.statusCode == 409) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> &&
            decoded['detail'] == 'mobile_number_already_exists') {
          return const AuthException('mobile_number_exists', statusCode: 409);
        }
      } on FormatException {
        return const AuthException('account_exists', statusCode: 409);
      }
      return const AuthException('account_exists', statusCode: 409);
    }
    if (response.statusCode == 422) {
      try {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map<String, dynamic> && decoded['detail'] is List) {
          final errors = decoded['detail'] as List;
          if (errors.isNotEmpty && errors.first is Map) {
            final first = errors.first as Map;
            final loc = first['loc'] is List
                ? (first['loc'] as List)
                : const [];
            final field = loc.isNotEmpty ? loc.last.toString() : '';
            final msg = first['msg']?.toString() ?? 'Invalid input';
            if (field == 'mobile_number') {
              return AuthException(
                'invalid_mobile',
                statusCode: 422,
                message: msg,
              );
            }
            if (field == 'password') {
              return AuthException(
                'weak_password',
                statusCode: 422,
                message: msg,
              );
            }
            if (field == 'email') {
              return AuthException(
                'invalid_email',
                statusCode: 422,
                message: msg,
              );
            }
            if (field == 'full_name') {
              return AuthException(
                'invalid_name',
                statusCode: 422,
                message: msg,
              );
            }
            return AuthException(
              'validation_error',
              statusCode: 422,
              message: field.isNotEmpty ? '$field: $msg' : msg,
            );
          }
        }
      } catch (_) {}
    }
    return AuthException(_errorCode(response), statusCode: response.statusCode);
  }

  String _errorCode(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final detail = decoded is Map<String, dynamic>
          ? decoded['detail']?.toString()
          : null;
      switch (detail) {
        case 'email_service_not_configured':
          return 'email_not_configured';
        case 'email_delivery_failed':
          return 'email_delivery_failed';
        case 'invalid_or_expired_reset_code':
          return 'reset_invalid_code';
      }
    } on FormatException {
      // Use the status code when the server response is not JSON.
    }
    if (response.statusCode == 401) return 'invalid_credentials';
    if (response.statusCode == 409) return 'account_exists';
    if (response.statusCode == 501) return 'reset_not_configured';
    if (response.statusCode >= 500) return 'server';
    return 'request_failed';
  }
}
