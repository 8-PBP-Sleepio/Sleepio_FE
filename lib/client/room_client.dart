// lib/client/room_client.dart
import 'dart:convert';

import 'package:http/http.dart';

import '../models/room_model.dart';
import '../utils/error_message_utils.dart';
import 'api_config.dart';

class RoomClient {
  static Future<List<RoomModel>> fetchAll() async {
    try {
      final response = await get(
        ApiConfig.uri('rooms'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(messageFromResponseBody(response.body));
      }

      final result = json.decode(response.body);
      final roomsData = result['data']['data'] as List<dynamic>;

      return roomsData.map((json) => RoomModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<RoomModel>> getRoomsByType(int roomTypeId) async {
    try {
      final response = await get(
        ApiConfig.uri(
          'rooms',
          queryParameters: {'room_type_id': roomTypeId.toString()},
        ),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(messageFromResponseBody(response.body));
      }

      final result = json.decode(response.body);
      final roomsData = result['data']['data'] as List<dynamic>;

      return roomsData.map((json) => RoomModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<RoomModel> getRoom(int roomId) async {
    try {
      final response = await get(
        ApiConfig.uri('rooms/$roomId'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(messageFromResponseBody(response.body));
      }

      final result = json.decode(response.body);
      return RoomModel.fromJson(result['data']);
    } catch (e) {
      return Future.error(toEnglishMessage(e));
    }
  }
}
