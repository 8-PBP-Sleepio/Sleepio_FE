import 'dart:convert';

String toEnglishMessage(
  Object? value, {
  String fallback = 'Something went wrong. Please try again.',
}) {
  final raw = value?.toString().trim() ?? '';
  if (raw.isEmpty) return fallback;

  var text = raw
      .replaceFirst(RegExp(r'^Exception:\s*'), '')
      .replaceFirst(RegExp(r'^Error:\s*'), '')
      .trim();

  final normalized = text.toLowerCase();

  if (normalized.contains('add-on berhasil dihapus')) {
    return 'Add-on removed successfully. The add-on fee will be refunded.';
  }
  if (normalized.contains('booking berhasil') ||
      normalized.contains('booking successful')) {
    return 'Booking completed successfully.';
  }
  if (normalized.contains('data tidak ditemukan') ||
      normalized.contains('data not found') ||
      normalized.contains('tidak ditemukan')) {
    return 'Data was not found.';
  }
  if (normalized.contains('forbidden')) {
    return 'You do not have permission to access this data.';
  }
  if (normalized.contains('unauthenticated') ||
      normalized.contains('belum login') ||
      normalized.contains('tidak login')) {
    return 'Please log in first.';
  }
  if (normalized.contains('email belum terdaftar') ||
      normalized.contains('email tidak terdaftar')) {
    return 'Email is not registered.';
  }
  if (normalized.contains('email sudah terdaftar') ||
      normalized.contains('email telah terdaftar') ||
      normalized.contains('email sudah digunakan') ||
      normalized.contains('email telah digunakan')) {
    return 'Email is already registered.';
  }
  if (normalized.contains('password salah') ||
      normalized.contains('kata sandi salah')) {
    return 'The password is incorrect.';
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
  if (normalized.contains('validasi gagal') ||
      normalized.contains('validation failed')) {
    return 'Validation failed. Please check your input.';
  }
  if (normalized.contains('payment gagal') ||
      normalized.contains('pembayaran gagal')) {
    return 'Payment failed. Please try again.';
  }
  if (normalized.contains('koneksi') ||
      normalized.contains('jaringan')) {
    return 'Connection error. Please check your internet connection.';
  }
  if (normalized.contains('server')) {
    return text;
  }
  if (RegExp(
    r'\b(gagal|tidak|belum|harus|pilih|kosong|masuk|daftar|hapus|ubah|bayar)\b',
  ).hasMatch(normalized)) {
    return fallback;
  }

  return text;
}

String messageFromResponseBody(
  String body, {
  String fallback = 'Request failed. Please try again.',
}) {
  try {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      final firstError = firstValidationMessage(decoded['errors']);
      if (firstError != null) return firstError;

      final message = decoded['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return toEnglishMessage(message, fallback: fallback);
      }
    }
  } catch (_) {
    // Use the plain body below when the response is not JSON.
  }

  return toEnglishMessage(body, fallback: fallback);
}

String? firstValidationMessage(Object? errors) {
  if (errors is! Map || errors.isEmpty) return null;

  final first = errors.values.first;
  if (first is List && first.isNotEmpty) {
    return toEnglishMessage(first.first);
  }
  if (first is String && first.isNotEmpty) {
    return toEnglishMessage(first);
  }

  return null;
}
