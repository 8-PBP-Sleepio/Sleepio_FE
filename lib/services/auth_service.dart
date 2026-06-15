import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../client/api_config.dart';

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

  static String get baseUrl => ApiConfig.baseUrl;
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
      'auth/login',
      body: {
        'email': email,
        'password': password,
        'device_name': 'sleepio_flutter',
      },
    );
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _postRegister(
      'auth/register',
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
    return continueWithGoogle(idToken: idToken);
  }

  static Future<AuthSession> registerWithGoogle({required String idToken}) {
    return continueWithGoogle(idToken: idToken);
  }

  static Future<AuthSession> continueWithGoogle({required String idToken}) {
    return _postAuth(
      'auth/google',
      body: {'id_token': idToken, 'device_name': 'sleepio_flutter'},
    );
  }

  static Future<void> logout() async {
    final session = currentSession;
    if (session == null) return;

    try {
      final response = await http
          .post(ApiConfig.uri('auth/logout'), headers: authHeaders)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromResponse(response));
      }

      currentSession = null;
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    }
  }

  static Future<Map<String, dynamic>> fetchProfile() async {
    try {
      final response = await http
          .get(ApiConfig.uri('profile'), headers: authHeaders)
          .timeout(const Duration(seconds: 15));

      final payload = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromPayload(payload, response.statusCode));
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthException(
          'Profile response from the server is invalid.',
        );
      }

      _updateCurrentUser(data);
      return data;
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? password,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      if (password != null && password.trim().isNotEmpty) 'password': password,
    };

    try {
      final response = await http
          .patch(
            ApiConfig.uri('profile'),
            headers: authHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final payload = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromPayload(payload, response.statusCode));
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthException(
          'Profile response from the server is invalid.',
        );
      }

      _updateCurrentUser(data);
      return data;
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    }
  }

  static Future<Map<String, dynamic>> updateProfilePhoto(
    String imagePath,
  ) async {
    final session = currentSession;
    if (session == null) {
      throw const AuthException('You are not logged in.');
    }

    try {
      final request =
          http.MultipartRequest('POST', ApiConfig.uri('profile/photo'))
            ..headers.addAll({
              'Accept': 'application/json',
              'Authorization': session.authorizationHeader,
            })
            ..files.add(await http.MultipartFile.fromPath('image', imagePath));

      final response = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final payload = _decodeBody(await response.stream.bytesToString());

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthException(_messageFromPayload(payload, response.statusCode));
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthException(
          'Profile photo response from the server is invalid.',
        );
      }

      _updateCurrentUser(data);
      return data;
    } on AuthException {
      rethrow;
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    } catch (error) {
      throw AuthException('Unable to upload profile photo: $error');
    }
  }

  static Future<Map<String, dynamic>> _postRegister(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await http
          .post(
            ApiConfig.uri(path),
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
          _englishErrorMessage(
            payload['message']?.toString() ?? 'Register request failed.',
          ),
        );
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) return <String, dynamic>{};

      final user = data['user'];
      return user is Map<String, dynamic> ? user : <String, dynamic>{};
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    }
  }

  static Future<AuthSession> _postAuth(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await http
          .post(
            ApiConfig.uri(path),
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
          _englishErrorMessage(
            payload['message']?.toString() ?? 'Authentication request failed.',
          ),
        );
      }

      final data = payload['data'];
      if (data is! Map<String, dynamic>) {
        throw const AuthException(
          'Authentication response from the server is invalid.',
        );
      }

      final token = data['access_token']?.toString();
      if (token == null || token.isEmpty) {
        throw const AuthException(
          'Authentication token was not found in the server response.',
        );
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
      try {
        await fetchProfile();
      } catch (_) {
        // Keep the authenticated session even if the profile endpoint is unavailable.
      }
      return session;
    } on TimeoutException {
      throw AuthException(
        'Connection to the server timed out at $baseUrl. Check the API address or backend.',
      );
    } on http.ClientException {
      throw AuthException(
        'Unable to connect to the server. Make sure the backend is running at $baseUrl.',
      );
    } on FormatException {
      throw const AuthException('Server response is not valid JSON.');
    }
  }

  static void _updateCurrentUser(Map<String, dynamic> user) {
    currentSession?.user.addAll(user);
  }

  static Map<String, dynamic> _decodeResponse(http.Response response) {
    return _decodeBody(response.body);
  }

  static Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(body);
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
      return 'Request failed (${response.statusCode}).';
    }
  }

  static String _messageFromPayload(Map<String, dynamic> payload, int status) {
    final firstError = _firstValidationError(payload['errors']);
    if (firstError != null) return _englishErrorMessage(firstError);

    final message = payload['message']?.toString();
    if (message != null && message.isNotEmpty) {
      return _englishErrorMessage(message);
    }

    return 'Request failed ($status).';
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

  static String _englishErrorMessage(String message) {
    final text = message.trim();
    if (text.isEmpty) return 'Request failed.';

    final normalized = text.toLowerCase();

    if (normalized.contains('email belum terdaftar') ||
        normalized.contains('email tidak terdaftar')) {
      return 'Email is not registered.';
    }

    if ((normalized.contains('email') &&
            normalized.contains('already') &&
            (normalized.contains('registered') ||
                normalized.contains('taken') ||
                normalized.contains('exists'))) ||
        normalized.contains('email sudah terdaftar') ||
        normalized.contains('email telah terdaftar') ||
        normalized.contains('email sudah digunakan') ||
        normalized.contains('email telah digunakan')) {
      return 'Email is already registered.';
    }

    if (normalized.contains('email atau password') &&
        normalized.contains('salah')) {
      return 'Email or password is incorrect.';
    }

    if (normalized.contains('password salah') ||
        normalized.contains('kata sandi salah')) {
      return 'Password is incorrect.';
    }

    if (normalized.contains('request register gagal')) {
      return 'Register request failed.';
    }

    if (normalized.contains('request auth gagal')) {
      return 'Authentication request failed.';
    }

    if (normalized.contains('request gagal')) {
      return 'Request failed.';
    }

    if (normalized.contains('response server bukan json')) {
      return 'Server response is not valid JSON.';
    }

    if (normalized.contains('response') &&
        normalized.contains('server') &&
        normalized.contains('tidak valid')) {
      return 'Server response is invalid.';
    }

    if (normalized.contains('token auth') &&
        normalized.contains('tidak ditemukan')) {
      return 'Authentication token was not found in the server response.';
    }

    return text;
  }
}
