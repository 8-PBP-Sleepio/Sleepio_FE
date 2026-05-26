import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthSession {
  const AuthSession({
    required this.tokenType,
    required this.accessToken,
    required this.user,
  });

  final String tokenType;
  final String accessToken;
  final Map<String, dynamic> user;

  String get authorizationHeader => '$tokenType $accessToken';
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService._();

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static AuthSession? currentSession;

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _trimTrailingSlash(_configuredBaseUrl);
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://127.0.0.1:8000/api';
  }

  static Map<String, String> get jsonHeaders => const {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  static Map<String, String> get authHeaders {
    final session = currentSession;

    return {
      ...jsonHeaders,
      if (session != null) 'Authorization': session.authorizationHeader,
    };
  }

  static Future<AuthSession> login({
    required String email,
    required String password,
  }) {
    return _postAuth(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
        'device_name': 'sleepio_flutter',
      },
    );
  }

  static Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _postAuth(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'device_name': 'sleepio_flutter',
      },
    );
  }

  static Future<AuthSession> loginWithGoogle({required String idToken}) {
    return _postAuth(
      '/auth/google',
      body: {'id_token': idToken, 'device_name': 'sleepio_flutter'},
    );
  }

  static Future<void> logout() async {
    final session = currentSession;
    if (session == null) return;

    final response = await http
        .post(Uri.parse('$baseUrl/auth/logout'), headers: authHeaders)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_messageFromResponse(response));
    }

    currentSession = null;
  }

  static Future<AuthSession> _postAuth(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final payload = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromPayload(payload, response.statusCode));
      }

      if (payload['status'] != true) {
        throw AuthException(
          payload['message']?.toString() ?? 'Request auth gagal.',
        );
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthException('Response auth dari server tidak valid.');
      }

      final token = data['access_token']?.toString();
      if (token == null || token.isEmpty) {
        throw const AuthException('Token auth tidak ditemukan dari server.');
      }

      final user = data['user'] is Map<String, dynamic>
          ? data['user'] as Map<String, dynamic>
          : <String, dynamic>{};

      final session = AuthSession(
        tokenType: data['token_type']?.toString() ?? 'Bearer',
        accessToken: token,
        user: user,
      );

      currentSession = session;
      return session;
    } on TimeoutException {
      throw const AuthException('Koneksi ke server timeout. Coba lagi.');
    } on http.ClientException {
      throw AuthException(
        'Tidak bisa terhubung ke server. Pastikan backend berjalan di $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Response server bukan JSON yang valid.');
    }
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded;

    return <String, dynamic>{};
  }

  static String _messageFromResponse(http.Response response) {
    try {
      return _messageFromPayload(
        _decodeResponse(response),
        response.statusCode,
      );
    } on FormatException {
      return 'Request gagal (${response.statusCode}).';
    }
  }

  static String _messageFromPayload(Map<String, dynamic> payload, int status) {
    final firstError = _firstValidationError(payload['errors']);
    if (firstError != null) return firstError;

    final message = payload['message']?.toString();
    if (message != null && message.isNotEmpty) return message;

    return 'Request gagal ($status).';
  }

  static String? _firstValidationError(Object? errors) {
    if (errors is! Map) return null;

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) {
        return value.first.toString();
      }

      if (value is String && value.isNotEmpty) {
        return value;
      }
    }

    return null;
  }

  static String _trimTrailingSlash(String value) {
    if (value.endsWith('/')) return value.substring(0, value.length - 1);
    return value;
  }
}
