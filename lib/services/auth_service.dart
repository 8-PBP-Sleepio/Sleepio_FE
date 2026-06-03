import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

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

  static const String baseUrl =
      'https://zombie-imprint-safeness.ngrok-free.dev/api';
  static AuthSession? currentSession;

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

  // Ambil profile dari backend
  static Future<Map<String, dynamic>> getProfile() async {
    final session = currentSession;
    if (session == null) {
      throw AuthException('User not logged in');
    }

    print('📡 Fetching profile from API...');

    final response = await http
        .get(Uri.parse('$baseUrl/profile'), headers: authHeaders)
        .timeout(const Duration(seconds: 15));

    final payload = _decodeResponse(response);
    print('Response status: ${response.statusCode}');
    print('Response body: $payload');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_messageFromPayload(payload, response.statusCode));
    }

    if (payload['status'] != true) {
      throw AuthException(
        payload['message']?.toString() ?? 'Failed to get profile',
      );
    }

    final userData = payload['data'] as Map<String, dynamic>;
    print('User data: ${userData['name']}');
    print('Profile photo URL: ${userData['profile_photo_url']}');

    // Update session with latest user data
    currentSession = AuthSession(
      tokenType: session.tokenType,
      accessToken: session.accessToken,
      user: userData,
    );

    return userData;
  }

  // Update profile (name, email, phone)
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final session = currentSession;
    if (session == null) {
      throw AuthException('User not logged in');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/profile'),
          headers: authHeaders,
          body: jsonEncode({'name': name, 'email': email, 'phone': phone}),
        )
        .timeout(const Duration(seconds: 15));

    final payload = _decodeResponse(response);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(_messageFromPayload(payload, response.statusCode));
    }

    if (payload['status'] != true) {
      throw AuthException(
        payload['message']?.toString() ?? 'Failed to update profile',
      );
    }

    final userData = payload['data'] as Map<String, dynamic>;

    // Update session
    currentSession = AuthSession(
      tokenType: session.tokenType,
      accessToken: session.accessToken,
      user: userData,
    );

    return userData;
  }

  // Update profile photo (image field)
  static Future<Map<String, dynamic>> updateProfilePhoto(
    String imagePath,
  ) async {
    final session = currentSession;
    if (session == null) {
      throw AuthException('User not logged in');
    }

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profile/photo'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': session.authorizationHeader,
      });

      final file = await http.MultipartFile.fromPath('image', imagePath);
      request.files.add(file);

      final response = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final responseBody = await response.stream.bytesToString();
      final decoded = jsonDecode(responseBody);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromPayload(decoded, response.statusCode));
      }

      if (decoded['status'] != true) {
        throw AuthException(
          decoded['message']?.toString() ?? 'Failed to update photo',
        );
      }

      final userData = decoded['data'] as Map<String, dynamic>;

      // Update session
      currentSession = AuthSession(
        tokenType: session.tokenType,
        accessToken: session.accessToken,
        user: userData,
      );

      return userData;
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Failed to update profile photo: $e');
    }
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
      throw AuthException(
        'Koneksi ke server timeout di $baseUrl. Cek alamat API atau backend.',
      );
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
}
