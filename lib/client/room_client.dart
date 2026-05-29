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

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      final roomsData = result['data']['data'];

      return roomsData.map((e) => RoomModel.fromJson(e)).toList();
    } catch (e) {
      print("🔴 Room Error: $e");
      return [];
    }
  }

  // 🔥 TAMBAHKAN METHOD INI
  static Future<List<RoomModel>> getRoomsByType(int roomTypeId) async {
    try {
      final fullUrl = 'http://$url:$port$endpoint?room_type_id=$roomTypeId';
      print("🟡 Get rooms by type URL: $fullUrl");

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      final roomsData = result['data']['data'];

      print("✅ Rooms found for type $roomTypeId: ${roomsData.length}");

      return roomsData.map((e) => RoomModel.fromJson(e)).toList();
    } catch (e) {
      print("🔴 GetRoomsByType Error: $e");
      return [];
    }
  }

  // 🔥 TAMBAHKAN JUGA METHOD INI (opsional)
  static Future<RoomModel> getRoom(int roomId) async {
    try {
      final fullUrl = 'http://$url:$port$endpoint/$roomId';

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      return RoomModel.fromJson(result['data']);
    } catch (e) {
      print("🔴 GetRoom Error: $e");
      return Future.error(e.toString());
    }
  }
}
