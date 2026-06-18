import 'dart:convert';

import 'package:http/http.dart' as http;

import '../client/api_config.dart';
import '../models/hotel_model.dart';
import '../utils/error_message_utils.dart';
import 'auth_service.dart';

class WishlistService {
  const WishlistService._();

  static Future<List<HotelModel>> loadHotels() async {
    final response = await http
        .get(ApiConfig.uri('wishlist'), headers: AuthService.authHeaders)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromResponse(response));
    }

    final decoded = _decodeBody(response.body);
    final hotels = _readDataList(decoded['data']);

    return hotels
        .whereType<Map<String, dynamic>>()
        .map(HotelModel.fromJson)
        .where((hotel) => hotel.id != 0)
        .toList();
  }

  static Future<bool> isWishlisted(int hotelId) async {
    final hotels = await loadHotels();
    return hotels.any((hotel) => hotel.id == hotelId);
  }

  static Future<bool> toggleByHotelId(int hotelId) async {
    final response = await http
        .post(
          ApiConfig.uri('wishlist/toggle'),
          headers: AuthService.authHeaders,
          body: jsonEncode({'hotel_id': hotelId}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromResponse(response));
    }

    final decoded = _decodeBody(response.body);
    final data = decoded['data'];
    if (data is Map<String, dynamic>) {
      return _parseBool(data['is_wishlisted']);
    }

    return decoded['message']?.toString().toLowerCase().contains('added') ??
        false;
  }

  static Future<void> remove(int hotelId) async {
    final response = await http
        .delete(
          ApiConfig.uri('wishlist/$hotelId'),
          headers: AuthService.authHeaders,
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromResponse(response));
    }
  }

  static Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  static List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }

    return const [];
  }

  static String _messageFromResponse(http.Response response) {
    try {
      final payload = _decodeBody(response.body);
      final message = payload['message']?.toString();
      if (message != null && message.isNotEmpty) {
        return toEnglishMessage(message);
      }
    } catch (_) {
      // Fall back to a generic status message below.
    }

    return 'Wishlist request failed (${response.statusCode}).';
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    final normalized = value?.toString().toLowerCase().trim();
    return normalized == 'true' || normalized == '1';
  }
}
