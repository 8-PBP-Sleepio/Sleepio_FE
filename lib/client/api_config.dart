class ApiConfig { // Kelas konfigurasi API.
  const ApiConfig._(); // Constructor private agar tidak dibuat instance.

  static const String _defaultScheme = 'https'; // Skema default untuk URL API.
  static const String _defaultHost = 'sleepiobe-production.up.railway.app'; // Host default backend.
  static const String _defaultPort = ''; // Port default, kosong jika tidak dipakai.
  static const String _defaultPath = 'api'; // Path default endpoint API.

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL'); // Base URL dari environment.
  static const String _definedScheme = String.fromEnvironment( // Skema dari environment.
    'API_SCHEME', // Nama variabel environment skema.
    defaultValue: _defaultScheme, // Gunakan skema default jika kosong.
  );
  static const String _definedHost = String.fromEnvironment( // Host dari environment.
    'API_HOST', // Nama variabel environment host.
    defaultValue: _defaultHost, // Gunakan host default jika kosong.
  );
  static const String _definedPort = String.fromEnvironment( // Port dari environment.
    'API_PORT', // Nama variabel environment port.
    defaultValue: _defaultPort, // Gunakan port default jika kosong.
  );
  static const String _definedPath = String.fromEnvironment( // Path dari environment.
    'API_PATH', // Nama variabel environment path.
    defaultValue: _defaultPath, // Gunakan path default jika kosong.
  );

  static String get baseUrl { // Getter untuk mengambil base URL API.
    final customBaseUrl = _definedBaseUrl.trim(); // Bersihkan base URL custom.
    if (customBaseUrl.isNotEmpty) return _normalizeBaseUrl(customBaseUrl); // Pakai custom jika tersedia.

    final scheme = _definedScheme.trim().replaceFirst(RegExp(r':+$'), ''); // Bersihkan skema dari tanda titik dua.
    final host = _definedHost // Ambil host yang sudah didefinisikan.
        .trim() // Hilangkan spasi di awal dan akhir.
        .replaceFirst(RegExp(r'^https?://'), '') // Hapus awalan http atau https.
        .replaceFirst(RegExp(r'/.*$'), ''); // Hapus path jika ikut tertulis.
    final port = _definedPort.trim(); // Bersihkan nilai port.
    final path = _definedPath.trim().replaceFirst(RegExp(r'^/+'), ''); // Bersihkan path dari slash awal.
    final authority = port.isEmpty ? host : '$host:$port'; // Gabungkan host dan port jika ada.

    return _normalizeBaseUrl('$scheme://$authority/$path'); // Bentuk dan normalisasi base URL.
  }

  static Uri uri(String path, {Map<String, String>? queryParameters}) { // Membuat URI lengkap untuk endpoint.
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), ''); // Hapus slash awal dari path endpoint.

    return Uri.parse( // Parse string URL menjadi Uri.
      '$baseUrl/$cleanPath', // Gabungkan base URL dengan path endpoint.
    ).replace(queryParameters: queryParameters); // Tambahkan query parameter jika ada.
  }

  static String assetUrl(String value) { // Membuat URL lengkap untuk asset.
    final cleanValue = value.trim(); // Bersihkan nilai asset.
    if (cleanValue.isEmpty) return ''; // Kembalikan kosong jika nilai kosong.

    final parsed = Uri.tryParse(cleanValue); // Coba parse nilai sebagai Uri.
    if (parsed != null && parsed.hasScheme) { // Cek apakah asset sudah berupa URL lengkap.
      return _normalizeRemoteAssetUrl(cleanValue); // Normalisasi URL asset remote.
    }

    final baseUri = Uri.parse(baseUrl); // Parse base URL menjadi Uri.
    final rootUri = baseUri.replace(path: '/', query: '', fragment: ''); // Ambil root domain tanpa path/query.
    final resolvedUrl = rootUri // Gunakan root URL sebagai dasar.
        .resolve(cleanValue.replaceFirst(RegExp(r'^/+'), '')) // Gabungkan dengan path asset.
        .toString(); // Ubah hasil Uri menjadi string.
    return _normalizeRemoteAssetUrl(resolvedUrl); // Normalisasi URL asset hasil resolusi.
  }

  static String _normalizeBaseUrl(String value) { // Membersihkan format base URL.
    return value.trim().replaceFirst(RegExp(r'/+$'), ''); // Hapus spasi dan slash akhir.
  }

  static String _normalizeRemoteAssetUrl(String value) { // Normalisasi URL asset remote tertentu.
    final parsed = Uri.tryParse(value); // Coba parse URL asset.
    if (parsed == null || parsed.host != 'via.placeholder.com') { // Lewati jika bukan placeholder lama.
      return value; // Kembalikan nilai asli.
    }

    final segments = parsed.pathSegments; // Ambil segmen path URL.
    if (segments.isEmpty) return value; // Kembalikan asli jika tidak ada segmen.

    final sizeWithFormat = segments.first; // Ambil ukuran dan format dari segmen pertama.
    final sizeMatch = RegExp( // Regex untuk membaca ukuran dan format.
      r'^(\d+x\d+)(?:\.([a-zA-Z0-9]+))?$', // Pola ukuran seperti 300x200.png.
    ).firstMatch(sizeWithFormat); // Cocokkan pola ke segmen pertama.
    if (sizeMatch == null) return value; // Kembalikan asli jika pola tidak cocok.

    final size = sizeMatch.group(1)!; // Ambil ukuran gambar.
    final format = sizeMatch.group(2) ?? 'png'; // Ambil format atau pakai png.
    final background = segments.length > 1 && segments[1].isNotEmpty // Cek apakah warna background tersedia.
        ? segments[1] // Gunakan background dari URL lama.
        : 'd9d9d9'; // Gunakan background default.

    return Uri( // Bangun URL placeholder baru.
      scheme: 'https', // Gunakan skema HTTPS.
      host: 'placehold.co', // Host pengganti untuk placeholder.
      pathSegments: [size, background, 'ffffff', format], // Susun path ukuran, warna, dan format.
      queryParameters: parsed.queryParameters.isEmpty // Cek apakah ada query parameter.
          ? null // Tidak kirim query jika kosong.
          : parsed.queryParameters, // Pertahankan query parameter lama.
    ).toString(); // Ubah Uri menjadi string.
  }
}
