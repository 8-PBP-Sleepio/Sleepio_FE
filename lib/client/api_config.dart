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
    if (parsed != null && parsed.hasScheme) {
      return _normalizeRemoteAssetUrl(cleanValue);
    }

    final baseUri = Uri.parse(baseUrl);
    final rootUri = baseUri.replace(path: '/', query: '', fragment: '');
    final resolvedUrl = rootUri
        .resolve(cleanValue.replaceFirst(RegExp(r'^/+'), ''))
        .toString();
    return _normalizeRemoteAssetUrl(resolvedUrl);
  }

  static String _normalizeBaseUrl(String value) {
    return value.trim().replaceFirst(RegExp(r'/+$'), '');
  }

  static String _normalizeRemoteAssetUrl(String value) {
    final parsed = Uri.tryParse(value);
    if (parsed == null || parsed.host != 'via.placeholder.com') {
      return value;
    }

    final segments = parsed.pathSegments;
    if (segments.isEmpty) return value;

    final sizeWithFormat = segments.first;
    final sizeMatch = RegExp(
      r'^(\d+x\d+)(?:\.([a-zA-Z0-9]+))?$',
    ).firstMatch(sizeWithFormat);
    if (sizeMatch == null) return value;

    final size = sizeMatch.group(1)!;
    final format = sizeMatch.group(2) ?? 'png';
    final background = segments.length > 1 && segments[1].isNotEmpty
        ? segments[1]
        : 'd9d9d9';

    return Uri(
      scheme: 'https',
      host: 'placehold.co',
      pathSegments: [size, background, 'ffffff', format],
      queryParameters: parsed.queryParameters.isEmpty
          ? null
          : parsed.queryParameters,
    ).toString();
  }
}
