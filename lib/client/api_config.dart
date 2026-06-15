class ApiConfig {
  const ApiConfig._();

  static const String _defaultScheme = 'https';
  static const String _defaultHost = 'zombie-imprint-safeness.ngrok-free.dev';
  static const String _defaultPort = '';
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

  static String assetUrl(String value) {
    final cleanValue = value.trim();
    if (cleanValue.isEmpty) return '';

    final parsed = Uri.tryParse(cleanValue);
    if (parsed != null && parsed.hasScheme) return cleanValue;

    final baseUri = Uri.parse(baseUrl);
    final rootUri = baseUri.replace(path: '/', query: '', fragment: '');
    return rootUri
        .resolve(cleanValue.replaceFirst(RegExp(r'^/+'), ''))
        .toString();
  }

  static String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/+$'), '');
  }
}
