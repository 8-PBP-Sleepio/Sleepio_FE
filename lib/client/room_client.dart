// lib/client/room_client.dart
import 'dart:convert';
import 'package:http/http.dart';
import '../models/room_model.dart';

class RoomClient {
  static final String url = '192.168.100.11';
  static final int port = 8000;
  static final String endpoint = '/api/v1/rooms';

  static Future<List<RoomModel>> fetchAll() async {
    try {
      final fullUrl = 'http://$url:$port$endpoint';
      print("🟡 Room URL: $fullUrl");

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      print("🟢 Room Response status: ${response.statusCode}");
      print(
        "🟢 Room Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}",
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);

      // 🔥 Cek struktur response
      print("🔍 result['data'] type: ${result['data'].runtimeType}");

      // Response paginated: data di result['data']['data']
      final roomsData = result['data']['data'];

      print("✅ Raw rooms count: ${roomsData.length}");

      final List<RoomModel> rooms = [];
      for (var roomJson in roomsData) {
        try {
          final room = RoomModel.fromJson(roomJson);
          rooms.add(room);
          print("✅ Room added: ${room.title} - ${room.pricePerNight}");
        } catch (e) {
          print("⚠️ Error parsing room: $e");
        }
      }

      print("✅ Total rooms parsed: ${rooms.length}");
      return rooms;
    } catch (e) {
      print("🔴 Room Error: $e");
      return [];
    }
  }
}
