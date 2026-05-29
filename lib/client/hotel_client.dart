// lib/client/hotel_client.dart
import 'dart:convert';
import 'package:http/http.dart';
import '../models/hotel_model.dart';

class HotelClient {
  static final String url = '192.168.100.11';
  static final int port = 8000;
  static final String endpoint = '/api/v1/hotels';

  static Future<HotelModel?> getHotel(int hotelId) async {
    try {
      final fullUrl = 'http://$url:$port$endpoint/$hotelId';
      print("🟡 Hotel URL: $fullUrl");

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      print("🟢 Hotel Response status: ${response.statusCode}");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      return HotelModel.fromJson(result['data']);
    } catch (e) {
      print("🔴 Hotel Error: $e");
      return null;
    }
  }
}
