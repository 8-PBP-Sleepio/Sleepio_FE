class ApiConfig {
  const ApiConfig._();

  static const String _defaultScheme = 'http';
  static const String _defaultHost = '192.168.94.100';
  static const String _defaultPort = '8000';
  static const String _defaultPath = 'api';

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String _definedScheme = String.fromEnvironment(
    'API_SCHEME',
    defaultValue: _defaultScheme,
  );
  static const String _definedHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: _defaultHost,
  );
  static const String _definedPort = String.fromEnvironment(
    'API_PORT',
    defaultValue: _defaultPort,
  );
  static const String _definedPath = String.fromEnvironment(
    'API_PATH',
    defaultValue: _defaultPath,
  );

  static String get baseUrl {
    final customBaseUrl = _definedBaseUrl.trim();
    if (customBaseUrl.isNotEmpty) return _normalizeBaseUrl(customBaseUrl);

    final scheme = _definedScheme.trim().replaceFirst(RegExp(r':+$'), '');
    final host = _definedHost
        .trim()
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceFirst(RegExp(r'/.*$'), '');
    final port = _definedPort.trim();
    final path = _definedPath.trim().replaceFirst(RegExp(r'^/+'), '');
    final authority = port.isEmpty ? host : '$host:$port';

    return _normalizeBaseUrl('$scheme://$authority/$path');
  }

  static Uri uri(String path, {Map<String, String>? queryParameters}) {
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');

    return Uri.parse(
      '$baseUrl/$cleanPath',
    ).replace(queryParameters: queryParameters);
  }

  static String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/+$'), '');
  }
}
