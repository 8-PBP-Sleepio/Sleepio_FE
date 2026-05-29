import 'dart:convert';
import 'package:http/http.dart';
import '../models/room_type_model.dart';

class RoomTypeClient {
  static final String url = '192.168.100.11';
  static final int port = 8000;
  static final String endpoint = '/api/v1/hotels';

  static Future<List<RoomTypeModel>> getRoomTypesByHotel(int hotelId) async {
    try {
      final fullUrl = 'http://$url:$port$endpoint/$hotelId/room-types';
      print("🟡 RoomTypes URL: $fullUrl");

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      print("🟢 RoomTypes Response status: ${response.statusCode}");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      final List<dynamic> data = result['data'];

      print("✅ RoomTypes found: ${data.length}");

      return data.map((json) => RoomTypeModel.fromJson(json)).toList();
    } catch (e) {
      print("🔴 RoomTypes Error: $e");
      return [];
    }
  }
}
