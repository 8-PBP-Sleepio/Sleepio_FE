// lib/client/room_type_client.dart
import 'dart:convert';

import 'package:http/http.dart';

import '../models/room_type_model.dart';
import 'api_config.dart';

class RoomTypeClient {
  static Future<List<RoomTypeModel>> getRoomTypesByHotel(int hotelId) async {
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId/room-types'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);
      final data = result['data'] as List<dynamic>;

      return data.map((json) => RoomTypeModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }
}
