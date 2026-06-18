// lib/client/hotel_client.dart
import 'dart:convert';

import 'package:http/http.dart';

import '../models/hotel_model.dart';
import '../utils/error_message_utils.dart';
import 'api_config.dart';

class HotelClient {
  static Future<HotelModel?> getHotel(int hotelId) async {
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(messageFromResponseBody(response.body));
      }

      final result = json.decode(response.body);
      return HotelModel.fromJson(result['data']);
    } catch (e) {
      return null;
    }
  }
}
