class ApiConfig {
  const ApiConfig._();

  static const String _defaultBaseUrl = 'http://10.32.248.80:8000/api';

  static const String _definedBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  static String get baseUrl {
    return _definedBaseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  }

  static Uri uri(String path, {Map<String, String>? queryParameters}) {
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');

    return Uri.parse(
      '$baseUrl/$cleanPath',
    ).replace(queryParameters: queryParameters);
  }
}
