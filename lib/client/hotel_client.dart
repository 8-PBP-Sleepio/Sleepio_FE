// lib/client/hotel_client.dart
import 'dart:convert'; // Decode response JSON.

import 'package:http/http.dart'; // Menggunakan request HTTP GET.

import '../models/hotel_model.dart'; // Model hotel dari backend.
import 'api_config.dart'; // Helper endpoint API.

// Client ini mengambil detail hotel yang dipakai pada alur booking.
class HotelClient {
  static Future<HotelModel?> getHotel(int hotelId) async {
    // Mengambil satu hotel berdasarkan ID.
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId'), // Endpoint detail hotel.
        headers: {"Accept": "application/json"}, // Minta response JSON.
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body); // Lempar error jika status bukan 2xx.
      }

      final result = json.decode(response.body); // Decode body response.
      return HotelModel.fromJson(result['data']); // Ubah data hotel menjadi model.
    } catch (e) {
      return null; // Jika gagal, kembalikan null agar UI bisa fallback.
    }
  }
}
