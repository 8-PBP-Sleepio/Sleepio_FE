// lib/client/addon_client.dart
import 'dart:convert'; // Mengubah response JSON menjadi data Dart.

import 'package:http/http.dart'; // Menggunakan request HTTP GET.

import '../models/addon_model.dart'; // Model add-on yang dipakai UI.
import 'api_config.dart'; // Helper untuk membuat endpoint API.

// Client ini mengambil daftar add-on dari backend.
class AddonClient {
  static Future<List<AddonModel>> fetchAll() async {
    // Mengambil semua add-on yang bisa dipilih saat booking.
    try {
      final response = await get(
        ApiConfig.uri('addons'), // Endpoint daftar add-on.
        headers: {"Accept": "application/json"}, // Minta response JSON.
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body); // Anggap gagal jika status bukan 2xx.
      }

      final result = json.decode(response.body); // Decode body response.
      final addonsData = result['data']['data'] as List<dynamic>; // Ambil list add-on dari response paginated.

      return addonsData.map((json) => AddonModel.fromJson(json)).toList(); // Ubah JSON menjadi model.
    } catch (e) {
      return []; // Jika gagal, kembalikan list kosong agar UI tetap aman.
    }
  }
}
