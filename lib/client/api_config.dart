class ApiConfig {
  const ApiConfig._();

  static const String _defaultBaseUrl = 'http://192.168.100.11:8000/api/v1';

  static const String _definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  static String get baseUrl {
    final value = _definedBaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');

    if (value.endsWith('/api')) {
      return '$value/v1';
    }

    return value;
  }

  static Uri uri(String path, {Map<String, String>? queryParameters}) {
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');

    return Uri.parse(
      '$baseUrl/$cleanPath',
    ).replace(queryParameters: queryParameters);
  }
}
